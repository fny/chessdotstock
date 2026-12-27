import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/lila_analysis.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';

/// Raised for a game that the analysis board cannot show.
class const UnsupportedChessComGame(final String reason) implements Exception {
  @override
  String toString() => reason;
}

/// Converts a chess.com game to the JSON that Lichess exports for its own games.
///
/// The result can be read with `ExportedGame.fromServerJson`.
Map<String, dynamic> chessComGameToLichessJson(ChessComGame game) {
  final variant = game.variant;
  if (variant == null) {
    throw const UnsupportedChessComGame('This chess variant is not supported.');
  }

  final PgnGame<PgnNodeData> pgn;
  final Position initialPosition;
  try {
    pgn = PgnGame.parsePgn(game.pgn);
    initialPosition = initialPositionOf(variant, game.initialFen);
  } catch (_) {
    throw const UnsupportedChessComGame('This game could not be read.');
  }

  Position position = initialPosition;
  final sans = <String>[];
  final clocks = <int>[];
  Move? lastMove;
  final positions = [initialPosition];
  for (final node in pgn.moves.mainline()) {
    final move = position.parseSan(node.san);
    if (move == null) {
      throw UnsupportedChessComGame('This game has a move that could not be read: ${node.san}');
    }
    final (next, san) = position.makeSan(move);
    sans.add(san);
    position = next;
    positions.add(next);
    lastMove = move;
    final clock = node.comments
        ?.map((comment) => PgnComment.fromPgn(comment).clock)
        .nonNulls
        .firstOrNull;
    if (clock != null) clocks.add(clock.inMilliseconds ~/ 10);
  }

  final opening = game.openingName;
  final phases = divideGame(positions);
  final perf = switch (variant) {
    Variant.standard || Variant.fromPosition => game.timeClass.speed.name,
    _ => variant.name,
  };

  return {
    'id': game.id.value,
    'rated': game.rated,
    'variant': variant.name,
    'speed': game.timeClass.speed.name,
    'perf': perf,
    'createdAt': game.startTime.millisecondsSinceEpoch,
    'lastMoveAt': game.endTime.millisecondsSinceEpoch,
    'status': _statusOf(game).name,
    'source': 'unknown',
    'players': {
      for (final side in Side.values)
        side.name: {'name': game.playerOf(side).username, 'rating': ?game.playerOf(side).rating},
    },
    'winner': ?game.winner?.name,
    if (opening != null) 'opening': {'eco': game.eco ?? '?', 'name': opening},
    'moves': sans.join(' '),
    'lastFen': position.fen,
    'lastMove': ?lastMove?.uci,
    // The clocks of daily games do not tell how long a player thought.
    if (game.timeClass.speed != Speed.correspondence && clocks.length == sans.length)
      'clocks': clocks,
    'division': {
      if (phases.middle case final middle?) 'middle': initialPosition.ply + middle,
      if (phases.end case final end?) 'end': initialPosition.ply + end,
    },
    if (game.clock case (:final initial, :final increment)?)
      'clock': {'initial': initial, 'increment': increment},
    'daysPerTurn': ?game.daysPerTurn,
    if (variant == Variant.chess960 || variant == Variant.fromPosition)
      'initialFen': initialPosition.fen,
  };
}

Position initialPositionOf(Variant variant, String? initialFen) => switch (variant) {
  Variant.chess960 ||
  Variant.fromPosition => Chess.fromSetup(Setup.parseFen(initialFen ?? kInitialFEN)),
  _ => variant.initialPosition,
};

GameStatus _statusOf(ChessComGame game) {
  // The winner has `win`: how the game ended is told by the result of the other player.
  final result = game.white.result == 'win' ? game.black.result : game.white.result;
  return switch (result) {
    'checkmated' => GameStatus.mate,
    'resigned' => GameStatus.resign,
    'timeout' || 'timevsinsufficient' => GameStatus.outoftime,
    'abandoned' => GameStatus.timeout,
    'stalemate' => GameStatus.stalemate,
    'agreed' || 'repetition' || 'insufficient' || '50move' => GameStatus.draw,
    'kingofthehill' || 'threecheck' => GameStatus.variantEnd,
    _ => GameStatus.unknownFinish,
  };
}
