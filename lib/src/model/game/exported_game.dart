import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/utils/json.dart';

part 'exported_game.freezed.dart';

typedef ClockData = ({Duration initial, Duration increment});

/// A lichess game fetched from the export API.
///
/// This usually represents a game that is finished and can be viewed by anyone, or accessed
/// offline.
/// It can also be an ongoing game that is not owned by the current user (e.g. a game of
/// a friend you're watching).
@freezed
sealed class const ExportedGame._() with BaseGame, _$ExportedGame, IndexableSteps {
  @Assert('steps.isNotEmpty')
  factory({
    required GameId id,
    required GameMeta meta,
    // TODO refactor to not include this field
    required LightExportedGame data,
    required IList<GameStep> steps,
    String? initialFen,
    required GameStatus status,
    Side? winner,

    /// The point of view of the current player or null if spectating.
    Side? youAre,
    bool? isThreefoldRepetition,
    required Player white,
    required Player black,
    IList<ExternalEval>? evals,
    IList<Duration>? clocks,
  }) = _ExportedGame;

  /// Create an exported game from the lichess api.
  ///
  /// Currently, those endpoints are supported:
  /// - GET /game/export/:id
  factory fromServerJson(Map<String, dynamic> json) => _archivedGameFromPick(pick(json).required());
}

/// A lichess game exported from the API, with less data than [ExportedGame].
///
/// This is commonly used to display a list of games.
/// Lichess endpoints that return this data:
/// - GET /api/games/user/:userId
/// - GET /api/games/export/_ids
@freezed
sealed class const LightExportedGame._() with _$LightExportedGame {
  const factory({
    required GameId id,
    required bool rated,
    required Speed speed,
    required Perf perf,
    required DateTime createdAt,
    required DateTime lastMoveAt,
    required GameStatus status,
    required Player white,
    required Player black,
    required Variant variant,
    LightOpening? opening,
    Side? winner,
    ClockData? clock,
    int? daysPerTurn,
  }) = _ExportedGameData;
}

IList<ExternalEval>? gameEvalsFromPick(RequiredPick pick) {
  return pick('analysis')
      .asListOrNull<ExternalEval>(
        (p0) => ExternalEval(
          cp: p0('eval').asIntOrNull(),
          mate: p0('mate').asIntOrNull(),
          bestMove: p0('best').asStringOrNull(),
          variation: p0('variation').asStringOrNull(),
          judgment: p0('judgment').letOrNull(
            (j) => (name: j('name').asStringOrThrow(), comment: j('comment').asStringOrThrow()),
          ),
        ),
      )
      ?.lock;
}

ExportedGame _archivedGameFromPick(RequiredPick pick) {
  final data = _lightExportedGameFromPick(pick);
  final clocks = pick('clocks')
      .asListOrNull<Duration>((p0) => Duration(milliseconds: p0.asIntOrThrow() * 10));
  final division = pick('division').letOrNull(_divisionFromPick);

  final initialFen = pick('initialFen').asStringOrNull();

  return ExportedGame(
    id: data.id,
    meta: GameMeta(
      createdAt: data.createdAt,
      variant: data.variant,
      speed: data.speed,
      perf: data.perf,
      rated: data.rated,
      clock: data.clock != null
          ? (initial: data.clock!.initial, increment: data.clock!.increment)
          : null,
      opening: data.opening,
      division: division,
    ),
    data: data,
    status: data.status,
    winner: data.winner,
    initialFen: initialFen,
    isThreefoldRepetition: pick('threefold').asBoolOrNull(),
    white: data.white,
    black: data.black,
    steps: pick('moves').letOrThrow((it) {
      final moves = it.asStringOrThrow();
      final movesList = moves.isEmpty ? <String>[] : moves.split(' ');

      // assume lichess always send initialFen with fromPosition and chess960
      Position position = (data.variant == Variant.fromPosition || data.variant == Variant.chess960)
          ? Chess.fromSetup(Setup.parseFen(initialFen!))
          : data.variant.initialPosition;
      int index = 0;
      final List<GameStep> steps = [GameStep(position: position)];
      Duration? clock = data.clock?.initial;
      for (final san in movesList) {
        final stepClock = clocks?[index];
        index++;
        final move = position.parseSan(san);
        // assume lichess only sends correct moves
        position = position.playUnchecked(move!);
        steps.add(
          GameStep(
            sanMove: SanMove(san, move),
            position: position,
            diff: MaterialDiff.fromPosition(position),
            archivedWhiteClock: index.isOdd ? stepClock : clock,
            archivedBlackClock: index.isEven ? stepClock : clock,
          ),
        );
        clock = stepClock;
      }
      return IList(steps);
    }),
    clocks: IList(clocks ?? []),
    evals: gameEvalsFromPick(pick),
  );
}

LightExportedGame _lightExportedGameFromPick(RequiredPick pick) {
  return LightExportedGame(
    id: pick('id').asGameIdOrThrow(),
    rated: pick('rated').asBoolOrThrow(),
    speed: pick('speed').asSpeedOrThrow(),
    perf: pick('perf').asPerfOrThrow(),
    createdAt: pick('createdAt').asDateTimeFromMillisecondsOrThrow(),
    lastMoveAt: pick('lastMoveAt').asDateTimeFromMillisecondsOrThrow(),
    status: pick('status').asGameStatusOrThrow(),
    white: pick('players', 'white').letOrThrow(_playerFromUserGamePick),
    black: pick('players', 'black').letOrThrow(_playerFromUserGamePick),
    winner: pick('winner').asSideOrNull(),
    variant: pick('variant').asVariantOrThrow(),
    clock: pick('clock').letOrNull(_clockDataFromPick),
    daysPerTurn: pick('daysPerTurn').asIntOrNull(),
    opening: pick('opening').letOrNull(_openingFromPick),
  );
}

LightOpening _openingFromPick(RequiredPick pick) {
  return LightOpening(eco: pick('eco').asStringOrThrow(), name: pick('name').asStringOrThrow());
}

ClockData _clockDataFromPick(RequiredPick pick) {
  return (
    initial: pick('initial').asDurationFromSecondsOrThrow(),
    increment: pick('increment').asDurationFromSecondsOrThrow(),
  );
}

Player _playerFromUserGamePick(RequiredPick pick) {
  return Player(
    name: pick('name').asStringOrNull(),
    rating: pick('rating').asIntOrNull(),
    ratingDiff: pick('ratingDiff').asIntOrNull(),
    analysis: pick('analysis').letOrNull(_playerAnalysisFromPick),
  );
}

PlayerAnalysis _playerAnalysisFromPick(RequiredPick pick) {
  return PlayerAnalysis(
    inaccuracies: pick('inaccuracy').asIntOrThrow(),
    mistakes: pick('mistake').asIntOrThrow(),
    blunders: pick('blunder').asIntOrThrow(),
    acpl: pick('acpl').asIntOrNull(),
    accuracy: pick('accuracy').asIntOrNull(),
    phases: pick('phases').letOrNull(
      (p) => (
        opening: p('opening').asIntOrNull(),
        middlegame: p('middlegame').asIntOrNull(),
        endgame: p('endgame').asIntOrNull(),
      ),
    ),
  );
}

Division _divisionFromPick(RequiredPick pick) {
  return Division(middlegame: pick('middle').asIntOrNull(), endgame: pick('end').asIntOrNull());
}
