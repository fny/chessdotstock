import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/game/material_diff.dart';

void main() {
  group('GameMaterialDiff', () {
    test('generation from position', () {
      final Position position = Position.setupPosition(
        Rule.chess,
        Setup.parseFen('r5k1/3Q1pp1/2p4p/4P1b1/p3R3/3P4/6PP/R5K1'),
      );
      final MaterialDiff diff = MaterialDiff.fromPosition(position);

      expect(diff.black.score, equals(-10));
      expect(diff.white.score, equals(10));
      expect(
        diff.black.pieces,
        equals(
          IMap<Role, int>(const {
            Role.king: 0,
            Role.queen: 0,
            Role.rook: 0,
            Role.bishop: 1,
            Role.knight: 0,
            Role.pawn: 1,
          }),
        ),
      );
      expect(
        diff.white.pieces,
        equals(
          IMap<Role, int>(const {
            Role.king: 0,
            Role.queen: 1,
            Role.rook: 1,
            Role.bishop: 0,
            Role.knight: 0,
            Role.pawn: 0,
          }),
        ),
      );
      expect(
        diff.black.capturedPieces,
        equals(
          IMap<Role, int>(const {
            Role.king: 0,
            Role.queen: 0,
            Role.rook: 0,
            Role.bishop: 2,
            Role.knight: 2,
            Role.pawn: 4,
          }),
        ),
      );
      expect(
        diff.white.capturedPieces,
        equals(
          IMap<Role, int>(const {
            Role.king: 0,
            Role.queen: 1,
            Role.rook: 1,
            Role.bishop: 1,
            Role.knight: 2,
            Role.pawn: 3,
          }),
        ),
      );

      expect(diff.white.checksGiven, null);
      expect(diff.black.checksGiven, null);
    });
    test('three-check', () {
      final Position position = Position.setupPosition(
        Rule.threecheck,
        Setup.parseFen('rnbqkbnr/ppp1pppp/3p4/1B6/4P3/8/PPPP1PPP/RNBQK1NR b KQkq - 2+3 1 2'),
      );
      final MaterialDiff diff = MaterialDiff.fromPosition(position);

      expect(diff.white.checksGiven, 1);
      expect(diff.black.checksGiven, 0);
    });

    test('horde returns empty material diff', () {
      final Position position = Position.setupPosition(
        Rule.horde,
        Setup.parseFen('rnbqkbnr/pppppppp/8/8/pppppppp/pppppppp/PPPPPPPP/PPPPPPPP w kq - 0 1'),
      );
      final MaterialDiff diff = MaterialDiff.fromPosition(position);

      for (final sideDiff in [diff.white, diff.black]) {
        expect(sideDiff.score, 0);
        expect(sideDiff.pieces.isEmpty, isTrue);
        expect(sideDiff.capturedPieces.isEmpty, isTrue);
        expect(sideDiff.checksGiven, null);
      }
    });

    test('crazyhouse returns empty material diff', () {
      final Position position = Position.setupPosition(
        Rule.crazyhouse,
        Setup.parseFen('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'),
      );
      final MaterialDiff diff = MaterialDiff.fromPosition(position);

      for (final sideDiff in [diff.white, diff.black]) {
        expect(sideDiff.score, 0);
        expect(sideDiff.pieces.isEmpty, isTrue);
        expect(sideDiff.capturedPieces.isEmpty, isTrue);
        expect(sideDiff.checksGiven, null);
      }
    });
  });
}
