import 'dart:convert';
import 'dart:io' as io;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/service/server_analysis_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../model/engine/fake_engine.dart';
import '../network/fake_http_client_factory.dart';
import '../test_container.dart';

/// An engine that always likes the first legal move, and thinks white is winning by a pawn.
class _FirstMoveEngine() extends FakeEngine {
  int searches = 0;

  /// When set, searches do not end by themselves.
  bool hold = false;

  @override
  void onGo(FakeEngineSession session, List<String> parts) {
    searches++;
    if (hold) return;
    // Slower than the cloud, as in real life.
    Future<void>.delayed(const Duration(milliseconds: 5), () {
      if (sessions.contains(session)) answer(session);
    });
  }

  @override
  void onStop(FakeEngineSession session) => answer(session);

  void answer(FakeEngineSession session) {
    final position = session.position!;
    final candidates = [
      for (final MapEntry(:key, :value) in position.legalMoves.entries)
        if (value.isNotEmpty) (key, value),
    ];
    if (candidates.isEmpty) return session.emit('bestmove (none)');
    final (from, dests) = candidates.first;
    final move = NormalMove(from: from, to: dests.squares.first).uci;
    final cp = position.turn == Side.white ? 100 : -100;
    session.emit('info depth 10 multipv 1 score cp $cp nodes 1000 time 10 pv $move');
    session.emit('bestmove $move');
  }
}

void main() {
  sqfliteFfiInit();

  final fixture = jsonDecode(
    io.File('test/fixtures/chesscom_games.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final games = (fixture['games'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(ChessComGame.new)
      .toList();
  final mateGame = games.firstWhere(
    (game) => game.black.result == 'checkmated' && game.timeClass == ChessComTimeClass.blitz,
  );
  final otherGame = games.firstWhere((game) => game.black.result == 'resigned');

  late _FirstMoveEngine engine;
  late List<Uri> requests;

  setUp(() {
    engine = _FirstMoveEngine();
    fakeEngine = engine;
    requests = [];
    cloudRequestInterval = Duration.zero;
  });

  Future<ProviderContainer> makeTestContainer({int cloudEvals = 0}) async {
    final client = MockClient((request) async {
      requests.add(request.url);
      if (request.url.path == '/api/cloud-eval' && requests.length <= cloudEvals) {
        final fen = request.url.queryParameters['fen']!;
        final position = Chess.fromSetup(Setup.parseFen(fen));
        final (from, dests) = [
          for (final MapEntry(:key, :value) in position.legalMoves.entries)
            if (value.isNotEmpty) (key, value),
        ].first;
        final move = NormalMove(from: from, to: dests.squares.first).uci;
        return http.Response(
          '{"fen":"$fen","knodes":1,"depth":40,"pvs":[{"moves":"$move","cp":20}]}',
          200,
        );
      }
      return http.Response('{"error":"Not found"}', 404);
    });
    final container = await makeContainer(
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => client),
        ),
        chessComDatabaseProvider: chessComDatabaseProvider.overrideWith((ref) async {
          final db = await openChessComDatabase(databaseFactoryFfi, inMemoryDatabasePath);
          ref.onDispose(db.close);
          return db;
        }),
      },
    );
    final storage = await container.read(chessComStorageProvider.future);
    await storage.saveGames('hero', const ChessComMonth(2026, 11), games, complete: true);
    container.read(localAnalysisServiceProvider.notifier).start();
    return container;
  }

  Future<void> untilDone(ProviderContainer container) async {
    for (var i = 0; i < 200; i++) {
      if (!container.read(localAnalysisServiceProvider).isActive) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('The analysis did not end');
  }

  test('analyses a game and stores the result', () async {
    final container = await makeTestContainer();
    final storage = await container.read(chessComStorageProvider.future);

    container.read(localAnalysisServiceProvider.notifier).enqueue([mateGame.id]);
    expect(container.read(localAnalysisServiceProvider).contains(mateGame.id), isTrue);
    await untilDone(container);

    final game = await container.read(gameRepositoryProvider).getGame(mateGame.id);
    // Every position but the last one, which is a checkmate.
    expect(engine.searches, game.steps.length - 1);
    expect(engine.commands, contains('go nodes 1000000'));

    final analysis = (await storage.getAnalysis(mateGame.id))!;
    expect(analysis.moves, hasLength(game.steps.length - 1));
    expect(analysis.moves.last, {'mate': 0});
    expect(analysis.moves.first, containsPair('eval', 100));
    expect(analysis.engine, 'Stockfish 19, 1M nodes per position');
    expect(game.playersAnalysis!.white.accuracy, isNotNull);
    expect(game.evals, hasLength(game.steps.length - 1));

    final summaries = await container.read(storedAnalysesProvider.future);
    expect(summaries[mateGame.id]!.whiteAccuracy, analysis.white['accuracy']);
    // Lichess never hears about the game itself.
    expect(requests.map((uri) => uri.path).toSet(), {'/api/cloud-eval'});
    expect(requests, hasLength(3));
  });

  test('takes the evaluations that Lichess has', () async {
    final container = await makeTestContainer(cloudEvals: 5);
    container.read(localAnalysisServiceProvider.notifier).enqueue([mateGame.id]);
    await untilDone(container);

    final game = await container.read(gameRepositoryProvider).getGame(mateGame.id);
    expect(engine.searches, game.steps.length - 1 - 5);
    expect(game.evals!.first.cp, 20);
  });

  test('does not talk to Lichess when it is not allowed to, and obeys the strength', () async {
    final container = await makeTestContainer(cloudEvals: 5);
    final prefs = container.read(precomputePreferencesProvider.notifier);
    await prefs.toggleCloud();
    await prefs.setStrength(PrecomputeStrength.custom);
    await prefs.setLimitKind(PrecomputeLimitKind.depth);
    await prefs.setDepth(12);
    container.read(localAnalysisServiceProvider.notifier).enqueue([mateGame.id]);
    await untilDone(container);

    expect(requests, isEmpty);
    expect(engine.commands, contains('go depth 12'));
    expect(engine.commands.where((command) => command.startsWith('go nodes')), isEmpty);
  });

  test('gives way to the analysis board, then goes on', () async {
    final container = await makeTestContainer();
    await container.read(precomputePreferencesProvider.notifier).toggleCloud();
    engine.hold = true;
    container.read(localAnalysisServiceProvider.notifier).enqueue([mateGame.id]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(engine.searches, 1);

    final shared = await container.read(engineProvider(engine.spec!).future);
    final boardSearch = shared.search(
      const SearchRequest(
        initialPosition: Chess.initial,
        moves: IListConst([]),
        variant: Variant.standard,
        limit: SearchLimit.infinite(),
        game: 'board',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // The interrupted search was thrown away, and nothing disturbs the one of the board.
    expect(engine.searches, 2);
    final running = container.read(localAnalysisServiceProvider).running!;
    expect(running.isWaitingForEngine, isTrue);
    expect(running.done, 1);

    engine.hold = false;
    boardSearch.stop();
    expect(await boardSearch.bestMove, isNotNull);
    await untilDone(container);
    final summaries = await container.read(storedAnalysesProvider.future);
    expect(summaries.containsKey(mateGame.id), isTrue);
  });

  test('can be cancelled, and does not store an incomplete analysis', () async {
    final container = await makeTestContainer();
    await container.read(precomputePreferencesProvider.notifier).toggleCloud();
    engine.hold = true;
    final service = container.read(localAnalysisServiceProvider.notifier);
    service.enqueue([mateGame.id, otherGame.id]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(container.read(localAnalysisServiceProvider).total, 2);
    service.cancelAll();
    await untilDone(container);
    expect(await container.read(storedAnalysesProvider.future), isEmpty);
  });

  test('a cancelled game can be analysed again at once', () async {
    final container = await makeTestContainer();
    await container.read(precomputePreferencesProvider.notifier).toggleCloud();
    engine.hold = true;
    final service = container.read(localAnalysisServiceProvider.notifier);
    service.enqueue([mateGame.id]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    engine.hold = false;
    service.cancel(mateGame.id);
    expect(container.read(localAnalysisServiceProvider).isActive, isFalse);
    service.analyseNow(mateGame.id);
    expect(container.read(localAnalysisServiceProvider).total, 1);
    await untilDone(container);
    final summaries = await container.read(storedAnalysesProvider.future);
    expect(summaries.containsKey(mateGame.id), isTrue);
  });

  test('tells why a game cannot be analysed, without technical details', () async {
    final container = await makeTestContainer();
    final messages = <String>[];
    container.read(uiEventBusProvider).stream.listen((event) {
      if (event case ShowErrorEvent(:final message)) {
        messages.add(message(lookupAppLocalizations(const Locale('en'))));
      }
    });
    final empty = ChessComGame({
      ...mateGame.json,
      'url': 'https://www.chess.com/game/live/1',
      'pgn': '[Event "Live Chess"]\n[Result "0-1"]\n\n0-1',
    });
    final storage = await container.read(chessComStorageProvider.future);
    await storage.saveGames('hero', const ChessComMonth(2026, 11), [empty], complete: true);
    container.read(localAnalysisServiceProvider.notifier).enqueue([
      empty.id,
      const GameId('missing0'),
    ]);
    await untilDone(container);
    await Future<void>.delayed(Duration.zero);
    expect(messages, [
      'Could not analyze the game. It has no moves.',
      'Could not analyze the game.',
    ]);
  });

  test('analyses the game on screen before the others', () async {
    final container = await makeTestContainer();
    await container.read(precomputePreferencesProvider.notifier).toggleCloud();
    engine.hold = true;
    final service = container.read(localAnalysisServiceProvider.notifier);
    service.enqueue([mateGame.id]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    engine.hold = false;
    service.analyseNow(otherGame.id);

    final order = <GameId>[];
    container.listen(storedAnalysesProvider, (_, next) {
      for (final id in next.value?.keys ?? const <GameId>[]) {
        if (!order.contains(id)) order.add(id);
      }
    });
    await untilDone(container);
    expect(order, [otherGame.id, mateGame.id]);
  });

  test('gives the rank of the game that is analysed, also while another one stops', () {
    final first = LocalAnalysisProgress(gameId: mateGame.id);
    final second = LocalAnalysisProgress(gameId: otherGame.id);
    expect(LocalAnalysisState(queue: [otherGame.id].lock, running: first, total: 2).current, 1);
    expect(LocalAnalysisState(running: second, total: 2).current, 2);
    // The running game was cancelled, and the next one has not started yet.
    expect(LocalAnalysisState(queue: [otherGame.id].lock, total: 1).current, 1);
    // The running game gives way to another one, and waits again.
    expect(
      LocalAnalysisState(queue: [otherGame.id, mateGame.id].lock, running: first, total: 2).current,
      1,
    );
  });

  test('updates the analysis screen while it works', () async {
    final container = await makeTestContainer();
    final provider = analysisControllerProvider(
      AnalysisOptions.archivedGame(orientation: Side.white, gameId: mateGame.id),
    );
    container.listen(provider, (_, _) {});
    final initial = await container.read(provider.future);
    expect(initial.canRequestServerAnalysis, isTrue);
    expect(initial.playersAnalysis, isNull);

    final sources = <ServerAnalysisSource?>[];
    container.listen(currentAnalysisProvider, (_, source) => sources.add(source));
    await container.read(provider.notifier).requestServerAnalysis();
    await untilDone(container);

    final state = container.read(provider).requireValue;
    expect(state.playersAnalysis, isNotNull);
    expect(state.acplChartData, isNotEmpty);
    expect(state.canRequestServerAnalysis, isFalse);
    expect(sources, [ServerAnalysisSource(gameId: mateGame.id), null]);
  });
}
