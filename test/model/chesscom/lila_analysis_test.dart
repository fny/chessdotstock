import 'dart:convert';
import 'dart:io' as io;

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/chesscom/lila_analysis.dart';
import 'package:lichess_mobile/src/model/common/chess.dart' show SanMove;

/// Rebuilds the raw evaluations of an analysis made by lichess.org from its export.
///
/// The export lacks the evaluation of the initial position, which is close to +0.2, and only has
/// the best move where it illustrates a judgment.
LilaAnalysis analysisOf(Map<String, dynamic> game) {
  final exported = (game['analysis'] as List<dynamic>).cast<Map<String, dynamic>>();
  Position position = Chess.initial;
  final positions = <Position>[position];
  final moves = <SanMove>[];
  final lines = <int, List<String>>{};
  for (final (i, san) in (game['moves'] as String).split(' ').indexed) {
    {
      if (exported[i]['variation'] case final String variation) {
        Position current = position;
        lines[i] = [
          for (final san in variation.split(' '))
            () {
              final move = current.parseSan(san)!;
              current = current.play(move);
              return move.uci;
            }(),
        ];
      }
    }
    final move = position.parseSan(san)!;
    moves.add(SanMove(san, move));
    position = position.play(move);
    positions.add(position);
  }
  return LilaAnalysis(
    positions: positions,
    moves: moves,
    evals: [
      PositionEval(cp: 18, pv: lines[0] ?? const []),
      for (var i = 0; i < moves.length; i++)
        PositionEval(
          cp: exported[i]['eval'] as int?,
          mate: exported[i]['mate'] as int?,
          pv: lines[i + 1] ?? const [],
        ),
    ],
  );
}

void main() {
  final games = (jsonDecode(
    io.File(io.Platform.environment['GAMES'] ?? 'test/fixtures/lichess_analysed_games.json')
        .readAsStringSync(),
  ) as List<dynamic>).cast<Map<String, dynamic>>();

  group('LilaAnalysis matches lichess.org', () {
    for (final game in games) {
      test('for the game ${game['id']}', () {
        final analysis = analysisOf(game);
        final json = analysis.toExportJson();
        final expected = (game['analysis'] as List<dynamic>).cast<Map<String, dynamic>>();

        expect(json.division, game['division']);
        for (var i = 0; i < expected.length; i++) {
          expect(json.moves[i], expected[i], reason: 'move $i');
        }

        final players = game['players'] as Map<String, dynamic>;
        for (final side in Side.values) {
          final player = json.players[side]!;
          final expectedPlayer = players[side.name] as Map<String, dynamic>;
          for (final key in ['inaccuracy', 'mistake', 'blunder']) {
            expect(player[key], expectedPlayer[key], reason: '$side $key');
          }
          // The evaluation of the initial position is not exactly known.
          expect(player['acpl'], closeTo(expectedPlayer['acpl'] as int, 1), reason: '$side acpl');
          expect(
            player['accuracy'],
            closeTo(expectedPlayer['accuracy'] as int, 1),
            reason: '$side accuracy',
          );
          final phases = expectedPlayer['phases'] as Map<String, dynamic>?;
          final actualPhases = player['phases'] as Map<String, int>?;
          expect(actualPhases?.keys, phases?.keys, reason: '$side phases');
          for (final phase in phases?.keys ?? const <String>[]) {
            expect(actualPhases![phase], closeTo(phases![phase] as int, 1), reason: '$side $phase');
          }
        }
      });
    }
  });
}
