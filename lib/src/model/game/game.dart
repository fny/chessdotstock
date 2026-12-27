import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/network/http.dart';

part 'game.freezed.dart';

final _dateFormat = DateFormat('yyyy.MM.dd');

/// Clamps negative durations to zero, so that lag compensation cannot produce a negative move
/// time.
Duration _atLeastZero(Duration duration) => duration < Duration.zero ? Duration.zero : duration;

/// The time spent on each move, in ply order, given the clock left after each one.
///
/// The time spent on a move is the clock the player had left after their previous move, plus the
/// increment, minus the clock they have left after this one. Each side's first move is reported as
/// [Duration.zero], since the clock is not running before it. This matches lila's own derivation
/// in `GameExt.computeMoveTimes`.
///
/// Returns an empty list when there are no clocks to derive them from (correspondence, unclocked
/// games and most PGN imports).
IList<Duration> moveTimesFromClocks(IList<Duration>? clocks, Duration increment) {
  if (clocks == null || clocks.isEmpty) {
    return const IListConst<Duration>([]);
  }
  return IList([
    for (var i = 0; i < clocks.length; i++)
      if (i < 2) Duration.zero else _atLeastZero(clocks[i - 2] + increment - clocks[i]),
  ]);
}

/// Common interface for all games.
abstract mixin class BaseGame() {
  StringId get id;

  GameMeta get meta;

  /// Game steps, cannot be empty.
  IList<GameStep> get steps;

  IList<ExternalEval>? get evals;
  IList<Duration>? get clocks;

  String? get initialFen;

  GameStatus get status;

  /// Whether the game is properly finished (not aborted).
  bool get finished => status.value >= GameStatus.mate.value;
  bool get aborted => status == GameStatus.aborted;

  /// This field is null if the game is being watched as a spectator, and
  /// represents the side that the current player is playing as otherwise.
  Side? get youAre;

  Side? get winner;

  bool? get isThreefoldRepetition;

  Player get white;
  Player get black;

  /// Opponent from the playing point of view. Null if spectating.
  Player? get opponent => youAre == null
      ? null
      : youAre == Side.white
      ? black
      : white;

  Position get lastPosition;

  Player playerOf(Side side) {
    return side == Side.white ? white : black;
  }

  PlayersAnalysis? get playersAnalysis => white.analysis != null && black.analysis != null
      ? (white: white.analysis!, black: black.analysis!)
      : null;

  /// The time spent on each move, in ply order, derived from [clocks].
  IList<Duration> get moveTimes =>
      moveTimesFromClocks(clocks, meta.clock?.increment ?? Duration.zero);

  /// Converts the game to a tree representation
  Root makeTree() {
    final initial = steps.first;
    final root = Root(position: initial.position);
    Node current = root;
    final clockIncrement = meta.clock?.increment ?? Duration.zero;
    Duration? whiteClock;
    Duration? blackClock;
    for (var i = 1; i < steps.length; i++) {
      final step = steps[i];
      final eval = evals?.elementAtOrNull(i - 1);
      final pgnEval = eval?.cp != null
          ? PgnEvaluation.pawns(pawns: cpToPawns(eval!.cp!), depth: eval.depth)
          : eval?.mate != null
          ? PgnEvaluation.mate(mate: eval!.mate, depth: eval.depth)
          : null;
      final clock = clocks?.elementAtOrNull(i - 1);
      Duration? emt;
      if (clock != null) {
        if (step.position.turn == Side.white) {
          if (whiteClock != null) {
            emt = whiteClock + clockIncrement - clock;
          }

          whiteClock = clock;
        } else {
          if (blackClock != null) {
            emt = blackClock + clockIncrement - clock;
          }
          blackClock = clock;
        }
      }

      final comment = eval != null || clock != null
          ? PgnComment(text: eval?.judgment?.comment, clock: clock, emt: emt, eval: pgnEval)
          : null;
      final nag = eval?.judgment != null ? _judgmentNameToNag(eval!.judgment!.name) : null;
      final nextNode = Branch(
        sanMove: step.sanMove!,
        position: step.position,
        lichessAnalysisComments: comment != null ? [comment] : null,
        nags: nag != null ? [nag] : null,
      );
      current.addChild(nextNode);

      // add analysis variation if any
      final variation = eval?.variation;
      if (variation != null) {
        Node variationNode = current;
        Position position = current.position;
        final moves = variation.split(' ');
        for (final san in moves) {
          final move = position.parseSan(san);
          position = position.playUnchecked(move!);
          final child = Branch(sanMove: SanMove(san, move), position: position);
          variationNode.addChild(child);
          variationNode = child;
        }
      }

      current = nextNode;
    }
    return root;
  }

  int? _judgmentNameToNag(String name) => switch (name) {
    'Inaccuracy' => 6,
    'Mistake' => 2,
    'Blunder' => 4,
    String() => null,
  };

  String makePgn() {
    final node = makeTree();
    final pgn = node.makePgn(
      IMap({
        'Event': '${meta.rated ? 'Rated' : ''} ${meta.perf.title} game',
        if (id case final GameId gameId when gameId.isLocal)
          'Site': 'Chess.com'
        else if (id case final GameId gameId)
          'Site': lichessGameUri(gameId).toString(),
        'Date': _dateFormat.format(meta.createdAt),
        'White': white.name ?? 'Anonymous',
        'Black': black.name ?? 'Anonymous',
        'Result': status.value >= GameStatus.mate.value
            ? winner == null
                  ? '½-½'
                  : winner == Side.white
                  ? '1-0'
                  : '0-1'
            : '*',
        if (white.rating != null) 'WhiteElo': white.rating!.toString(),
        if (black.rating != null) 'BlackElo': black.rating!.toString(),
        if (white.ratingDiff != null)
          'WhiteRatingDiff': '${white.ratingDiff! > 0 ? '+' : ''}${white.ratingDiff!}',
        if (black.ratingDiff != null)
          'BlackRatingDiff': '${black.ratingDiff! > 0 ? '+' : ''}${black.ratingDiff!}',
        'Variant': meta.variant.pgnName,
        if (meta.clock != null)
          'TimeControl': '${meta.clock!.initial.inSeconds}+${meta.clock!.increment.inSeconds}',
        if (initialFen != null) 'SetUp': '1',
        'FEN': ?initialFen,
        if (meta.opening != null) 'ECO': meta.opening!.eco,
        if (meta.opening != null) 'Opening': meta.opening!.name,
      }),
    );
    return pgn;
  }
}

/// A mixin that provides methods to access game data at a specific step.
mixin IndexableSteps on BaseGame {
  String get sanMoves => steps.where((e) => e.sanMove != null).map((e) => e.sanMove!.san).join(' ');

  Duration? archivedClockOf(Side side, int cursor) {
    return side == Side.white ? steps[cursor].archivedWhiteClock : steps[cursor].archivedBlackClock;
  }

  Move? get lastMove {
    return steps.last.sanMove?.move;
  }

  Position get initialPosition => steps.first.position;

  @override
  Position get lastPosition => steps.last.position;
}

@freezed
sealed class const GameMeta._() with _$GameMeta {
  @Assert('!(clock != null && daysPerTurn != null)')
  const factory({
    required DateTime createdAt,
    required bool rated,
    required Variant variant,
    required Speed speed,
    required Perf perf,
    ({Duration initial, Duration increment})? clock,
    int? daysPerTurn,

    /// Opening of the game, only available once finished
    LightOpening? opening,

    /// Game phases of the game, only avaible once finished
    Division? division,
  }) = _GameMeta;
}

@freezed
sealed class GameStep with _$GameStep {
  const factory({
    required Position position,
    SanMove? sanMove,
    MaterialDiff? diff,

    /// The remaining white clock time at this step. Only available when the
    /// game is finished.
    Duration? archivedWhiteClock,

    /// The remaining black clock time at this step. Only available when the
    /// game is finished.
    Duration? archivedBlackClock,
  }) = _GameStep;
}
