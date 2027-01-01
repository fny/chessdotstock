import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game_converter.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/lichess_analysis_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/lila_analysis.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/server_eval_event.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:logging/logging.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

part 'local_analysis_service.freezed.dart';

final _logger = Logger('LocalAnalysisService');

/// After how many positions in a row that Lichess does not know we stop asking.
const _kMaxCloudMisses = 3;

/// How long the engine must be left alone by the analysis board before we use it.
const _kIdleDelay = Duration(milliseconds: 400);

/// How often the analysis screen is updated while its game is being analyzed.
const _kProgressInterval = Duration(milliseconds: 700);

/// The time between two requests to the cloud, which refuses clients that ask too fast.
@visibleForTesting
Duration cloudRequestInterval = const Duration(milliseconds: 1200);

/// How long to leave the cloud alone when it says we ask too much.
const _kCloudCooldown = Duration(minutes: 1);

/// How many times a search may end without a result before giving up.
const _kMaxEmptySearches = 5;

/// Why a game could not be analyzed, for the user.
class const LocalAnalysisFailure(
  /// Why, for the user.
  final String Function(AppLocalizations l10n) reason,
) implements Exception {
  @override
  String toString() => reason(lookupAppLocalizations(const Locale('en')));
}

/// A provider for [LocalAnalysisService].
final localAnalysisServiceProvider = NotifierProvider<LocalAnalysisService, LocalAnalysisState>(
  LocalAnalysisService.new,
  name: 'LocalAnalysisServiceProvider',
);

/// Makes the computer analysis of whole games on this device, one game at a time.
///
/// It plays the part of the Lichess server for the games that are not on lichess.org: the progress
/// goes through [ServerAnalysisService], like that of a server analysis, so the analysis screens
/// need not know the difference.
///
/// The engine is shared with the analysis board, which always goes first: a search that the board
/// interrupts is started again once the engine is idle.
class LocalAnalysisService() extends Notifier<LocalAnalysisState> {
  _Run? _run;

  /// What was found about the games whose analysis was interrupted.
  final Map<GameId, ({String limit, List<PositionEval?> evals})> _partialEvals = {};

  DateTime? _cloudBlockedUntil;

  @override
  LocalAnalysisState build() {
    ref.onDispose(() => _run?.cancel());
    return const LocalAnalysisState();
  }

  /// Makes the service answer the analysis requests of the analysis screens.
  void start() {
    ref.read(serverAnalysisServiceProvider).localAnalyser = analyseNow;
  }

  /// Analyses the game [id] before any other.
  void analyseNow(GameId id) {
    if (state.running?.gameId == id) return;
    final interrupted = state.running?.gameId;
    state = state.copyWith(
      queue: [id, ?interrupted, ...state.queue.where((other) => other != id)].lock,
      total: state.contains(id) ? state.total : state.total + 1,
    );
    if (_run case final run?) {
      // The loop moves on to the first game of the queue.
      run.cancel();
    } else {
      unawaited(_processQueue());
    }
  }

  /// Analyses the games [ids], after the ones that are already waiting.
  void enqueue(Iterable<GameId> ids) {
    final added = ids.where((id) => !state.contains(id)).toList();
    if (added.isEmpty) return;
    state = state.copyWith(queue: state.queue.addAll(added), total: state.total + added.length);
    if (_run == null) unawaited(_processQueue());
  }

  /// Gives up on the game [id].
  void cancel(GameId id) {
    if (!state.contains(id)) return;
    final isRunning = state.running?.gameId == id;
    state = state.copyWith(
      queue: state.queue.remove(id),
      total: state.total - 1,
      // At once, for the game to be accepted again while the engine is still stopping.
      running: isRunning ? null : state.running,
    );
    if (isRunning) _run?.cancel();
  }

  void cancelAll() {
    state = const LocalAnalysisState();
    _run?.cancel();
  }

  Future<void> _processQueue() async {
    unawaited(_setWakelock(true));
    final engines = _EngineLease(ref);
    try {
      while (ref.mounted && state.queue.isNotEmpty) {
        final id = state.queue.first;
        final run = _run = _Run(id);
        state = state.copyWith(
          queue: state.queue.removeAt(0),
          running: LocalAnalysisProgress(gameId: id),
        );
        try {
          await _analyse(run, engines);
        } catch (e, st) {
          _logger.warning('Could not analyze the game $id', e, st);
          if (ref.mounted) {
            // The other errors would mean nothing to the user.
            final reason = switch (e) {
              LocalAnalysisFailure(:final reason) => reason,
              UnsupportedChessComGame(:final reason) => reason,
              _ => null,
            };
            ref
                .read(uiEventBusProvider)
                .emit(
                  ShowErrorEvent(
                    (l10n) => [l10n.appGameNotAnalyzed, ?reason?.call(l10n)].join(' '),
                  ),
                );
          }
        }
        if (!ref.mounted) return;
        ref.read(serverAnalysisServiceProvider).endLocalAnalysis(id);
        state = state.copyWith(running: null);
      }
    } finally {
      _run = null;
      engines.release();
      if (ref.mounted) state = const LocalAnalysisState();
      unawaited(_setWakelock(false));
    }
  }

  Future<void> _analyse(_Run run, _EngineLease engines) async {
    final id = run.gameId;
    final prefs = ref.read(precomputePreferencesProvider);
    final limit = prefs.searchLimit;

    final game = await ref.read(gameRepositoryProvider).getGame(id);
    if (game.steps.length < 2) throw LocalAnalysisFailure((l10n) => l10n.appReasonNoMoves);
    if (run.isCancelled) return;

    final variant = game.meta.variant;
    final positions = game.steps.map((step) => step.position).toList();
    final moves = game.steps.map((step) => step.sanMove).nonNulls.toList();

    final partial = _partialEvals.remove(id);
    final evals = partial != null && partial.limit == prefs.limitDescription
        ? partial.evals
        : [for (final position in positions) _evalOfFinishedGame(position)];
    if (evals.every((eval) => eval == null)) {
      _logger.info('Analyzing $id: ${moves.length} moves, ${prefs.limitDescription}');
    }

    final server = ref.read(serverAnalysisServiceProvider)..beginLocalAnalysis(id);
    final sinceLastEvent = Stopwatch()..start();

    LilaAnalysis analysis() =>
        LilaAnalysis(positions: positions, moves: moves, evals: evals.toList());

    void setEval(int index, PositionEval eval, {bool fromCloud = false}) {
      evals[index] = eval;
      final running = state.running;
      if (running == null || run.isCancelled) return;
      state = state.copyWith(
        running: running.copyWith(
          done: evals.nonNulls.length,
          fromCloud: running.fromCloud + (fromCloud ? 1 : 0),
        ),
      );
      if (sinceLastEvent.elapsed > _kProgressInterval && evals.contains(null)) {
        sinceLastEvent.reset();
        server.publishLocalAnalysis(
          id,
          ServerEvalEvent.fromJson(analysis().toProgressEvent(id.value)),
        );
      }
    }

    state = state.copyWith(
      running: state.running?.copyWith(done: evals.nonNulls.length, total: evals.length),
    );

    String? engineName;
    try {
      // The cloud knows the opening and the engine starts from the end: they can work at the same
      // time.
      if (lichessCloudEnabled && prefs.useCloud) {
        unawaited(_fillFromCloud(run, positions, variant, evals, setEval));
      }

      // From the end, like the clients of Lichess: what the engine learned about a position is
      // still in its memory when it gets to the one before.
      for (var i = evals.length - 1; i >= 0; i--) {
        if (run.isCancelled) return;
        if (evals[i] != null) continue;
        // Again for each position: a screen that is closed lets the device sleep again.
        unawaited(_setWakelock(true));
        final engine = await engines.engineFor(await _specFor(variant, positions.first));
        engineName = engine.name.value ?? engineName;
        final eval = await _search(
          run,
          engine,
          SearchRequest(
            initialPosition: positions.first,
            moves: IList([
              for (var j = 0; j < i; j++) positions[j].normalizeMove(moves[j].move).uci,
            ]),
            variant: variant,
            limit: limit,
            // The same number as the analysis board: changing it makes the engine start over.
            threads: ref
                .read(engineBudgetProvider)
                .analysisThreads(ref.read(engineEvaluationPreferencesProvider).numEngineCores),
            // The same as the analysis board too, so that they share what the engine learned.
            game: EvaluationContext(id: id, variant: variant, initialPosition: positions.first),
          ),
          positions[i].turn,
        );
        if (eval == null) return;
        if (evals[i] == null) setEval(i, eval);
      }
    } finally {
      if (evals.contains(null)) {
        _partialEvals[id] = (limit: prefs.limitDescription, evals: evals);
      }
    }
    if (run.isCancelled && evals.contains(null)) return;

    final complete = analysis();
    final json = complete.toExportJson();
    await ref
        .read(storedAnalysesProvider.notifier)
        .add(
          id,
          StoredAnalysis(
            engine: engineName != null
                ? '$engineName, ${prefs.limitDescription}'
                : kLichessCloudEngine,
            moves: json.moves,
            white: json.players[Side.white]!,
            black: json.players[Side.black]!,
            division: json.division,
          ),
        );
    if (!ref.mounted) return;
    server.publishLocalAnalysis(id, ServerEvalEvent.fromJson(complete.toProgressEvent(id.value)));
  }

  /// Takes the evaluations of the opening from Lichess, until it does not know the positions.
  Future<void> _fillFromCloud(
    _Run run,
    List<Position> positions,
    Variant variant,
    List<PositionEval?> evals,
    void Function(int index, PositionEval eval, {bool fromCloud}) setEval,
  ) async {
    if (_cloudBlockedUntil?.isAfter(DateTime.now()) ?? false) return;
    final repository = ref.read(lichessAnalysisRepositoryProvider);
    var misses = 0;
    for (var i = 0; i < positions.length && misses < _kMaxCloudMisses; i++) {
      if (evals[i] != null) continue;
      try {
        if (i > 0) await Future<void>.delayed(cloudRequestInterval);
        if (run.isCancelled || !evals.contains(null)) return;
        final eval = await repository.getCloudEval(positions[i], variant);
        if (run.isCancelled || !ref.mounted) return;
        if (eval == null) {
          misses++;
        } else {
          misses = 0;
          if (evals[i] == null) setEval(i, eval, fromCloud: true);
        }
      } catch (e) {
        // The engine can do without it.
        _logger.info('No cloud evaluations: $e');
        _cloudBlockedUntil = DateTime.now().add(_kCloudCooldown);
        return;
      }
    }
  }

  /// Runs a search to its end, however many times it takes, unless [run] is cancelled.
  Future<PositionEval?> _search(_Run run, Engine engine, SearchRequest request, Side turn) async {
    var emptySearches = 0;
    while (!run.isCancelled) {
      if (engine.isDead) throw LocalAnalysisFailure((l10n) => l10n.appReasonEngine);
      if (engine.isSearching.value) {
        state = state.copyWith(running: state.running?.copyWith(isWaitingForEngine: true));
        await run.orCancelled(_untilIdle(engine));
        await run.orCancelled(Future<void>.delayed(_kIdleDelay));
        continue;
      }

      if (state.running case final running? when running.isWaitingForEngine) {
        state = state.copyWith(running: running.copyWith(isWaitingForEngine: false));
      }
      final search = run.search = engine.search(request);
      UciInfo? last;
      // Both, because the last lines may be delivered after the best move.
      final (_, bestMove) = await (
        search.infos.forEach((info) {
          if (info.multiPv == 1 && !info.isLowerBound && !info.isUpperBound && info.pv.isNotEmpty) {
            last = info;
          }
        }),
        search.bestMove,
      ).wait;
      run.search = null;

      if (run.isCancelled) return null;
      // Another search took over: this one was cut short.
      if (!engine.isDead && engine.isSearching.value) continue;
      if (bestMove != null) {
        if (last case final info?) {
          final sign = turn == Side.white ? 1 : -1;
          return PositionEval(
            cp: info.cp != null ? info.cp! * sign : null,
            mate: info.mate != null ? info.mate! * sign : null,
            pv: info.pv.toList(),
          );
        }
      }
      if (++emptySearches >= _kMaxEmptySearches) {
        throw LocalAnalysisFailure((l10n) => l10n.appReasonEngine);
      }
      await Future<void>.delayed(_kIdleDelay);
    }
    return null;
  }

  Future<void> _untilIdle(Engine engine) {
    final completer = Completer<void>();
    void listener() {
      if (engine.isSearching.value || completer.isCompleted) return;
      engine.isSearching.removeListener(listener);
      completer.complete();
    }

    engine.isSearching.addListener(listener);
    unawaited(
      engine.death.then((_) {
        if (!completer.isCompleted) completer.complete();
      }),
    );
    return completer.future;
  }

  Future<EngineSpec> _specFor(Variant variant, Position initialPosition) async {
    if (!officialStockfishVariants.contains(variant) || hasNonStandardMaterial(initialPosition)) {
      return const StockfishSpec.fairy();
    }
    final nnueService = ref.read(stockfishNnueServiceProvider);
    return await nnueService.checkNNUEFile()
        ? StockfishSpec.latest(nnuePath: nnueService.nnueFile.path)
        : const StockfishSpec.light();
  }

  /// Keeps the screen on: iOS stops the engine soon after the app leaves the foreground.
  Future<void> _setWakelock(bool enable) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (e) {
      _logger.fine('Could not change the wakelock: $e');
    }
  }
}

/// The evaluation of a position where the game is over, which an engine cannot search.
PositionEval? _evalOfFinishedGame(Position position) {
  if (!position.isGameOver) return null;
  // The side to move is the one that was checkmated, or that lost by the rules of the variant.
  return position.outcome?.winner == position.turn.opposite
      ? const PositionEval(mate: 0)
      : const PositionEval(cp: 0);
}

/// The analysis of one game.
class _Run(final GameId gameId) {
  final _cancelled = Completer<void>();

  /// The search that is running for this game.
  Search? search;

  bool get isCancelled => _cancelled.isCompleted;

  void cancel() {
    if (isCancelled) return;
    _cancelled.complete();
    search?.stop();
  }

  /// Waits for [future], but not longer than the run.
  Future<void> orCancelled(Future<void> future) => Future.any([future, _cancelled.future]);
}

/// Holds on to the engine from one position, and one game, to the next.
class _EngineLease(final Ref _ref) {
  EngineSpec? _spec;
  ProviderSubscription<AsyncValue<Engine>>? _subscription;

  Future<Engine> engineFor(EngineSpec spec) {
    if (_spec != spec) {
      release();
      _spec = spec;
      _subscription = _ref.listen<AsyncValue<Engine>>(engineProvider(spec), (_, _) {});
    }
    return _ref.read(engineProvider(spec).future);
  }

  void release() {
    _subscription?.close();
    _subscription = null;
    _spec = null;
  }
}

@freezed
sealed class const LocalAnalysisState._() with _$LocalAnalysisState {
  const factory({
    /// The games that wait for their turn.
    @Default(IListConst<GameId>([])) IList<GameId> queue,
    LocalAnalysisProgress? running,

    /// The number of games since the queue was last empty.
    @Default(0) int total,
  }) = _LocalAnalysisState;

  bool get isActive => running != null || queue.isNotEmpty;

  /// The rank, among [total], of the game that is being analyzed, or of the next one while the
  /// previous one stops.
  int get current => total - {...queue, ?running?.gameId}.length + 1;

  /// Whether the game [id] is being analyzed, or is going to be.
  bool contains(GameId id) => running?.gameId == id || queue.contains(id);
}

@freezed
sealed class const LocalAnalysisProgress._() with _$LocalAnalysisProgress {
  const factory({
    required GameId gameId,

    /// How many positions are evaluated, among [total].
    @Default(0) int done,
    @Default(0) int total,

    /// How many of them had an evaluation on lichess.org.
    @Default(0) int fromCloud,

    /// Whether the analysis is paused while the analysis board uses the engine.
    @Default(false) bool isWaitingForEngine,
  }) = _LocalAnalysisProgress;

  double get fraction => total == 0 ? 0 : done / total;
}
