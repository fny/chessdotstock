import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final fixture = jsonDecode(
    io.File('test/fixtures/chesscom_games.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  // The games of the fixture all have the same address in their PGN.
  final games = [
    for (final (index, json)
        in (fixture['games'] as List<dynamic>).cast<Map<String, dynamic>>().indexed)
      ChessComGame({
        ...json,
        'pgn': (json['pgn'] as String).replaceFirst(
          RegExp(r'\[Link "[^"]*"\]'),
          '[Link "https://www.chess.com/game/live/uuid-$index"]',
        ),
      }),
  ];
  final pgnGames = ChessComGame.parsePgnFile(games.map((game) => game.pgn).join('\n\n\n'));

  test('reads from a PGN file what the other list says of the games', () {
    expect(pgnGames, hasLength(games.length));
    for (final (index, game) in games.indexed) {
      final pgnGame = pgnGames[index];
      expect(pgnGame.link, game.link);
      expect(pgnGame.endTime, game.endTime);
      expect(pgnGame.white, game.white);
      expect(pgnGame.black, game.black);
      expect(pgnGame.winner, game.winner);
      expect(pgnGame.timeClass, game.timeClass);
      expect(pgnGame.timeControl, game.timeControl);
      expect(pgnGame.variant, game.variant);
      expect(pgnGame.openingName, game.openingName);
      expect(pgnGame.finalFen, game.finalFen);
    }
  });

  test('skips what is not a game', () {
    expect(ChessComGame.parsePgnFile(''), isEmpty);
    expect(ChessComGame.parsePgnFile('[Event "Live Chess"]\n[White "a"]\n\n1. e4 *'), isEmpty);
  });

  test('reads the dates of chess.com', () {
    expect(
      ChessComRepository.parseLastModified('Sunday, 27-Dec-2026 03:09:41 GMT+0000')?.toUtc(),
      DateTime.utc(2026, 12, 27, 3, 9, 41),
    );
    expect(
      ChessComRepository.parseLastModified('Sun, 27 Dec 2026 03:09:41 GMT')?.toUtc(),
      DateTime.utc(2026, 12, 27, 3, 9, 41),
    );
    expect(ChessComRepository.parseLastModified('yesterday'), isNull);
    expect(ChessComRepository.parseLastModified(null), isNull);
  });

  group('merging the lists', () {
    const month = ChessComMonth(2026, 12);
    late ChessComStorage storage;

    setUp(() async {
      final db = await openChessComDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
      addTearDown(db.close);
      storage = ChessComStorage(db);
    });

    Future<List<ChessComGame>> merge(List<ChessComGame> games, List<ChessComGame> pgnGames) =>
        storage.mergeGames('hero', month, games: games, pgnGames: pgnGames, complete: false);

    test('adds the missing games once', () async {
      final merged = await merge(games.sublist(2), pgnGames);
      expect(merged.map((game) => game.link).toSet(), games.map((game) => game.link).toSet());
      expect(merged, hasLength(games.length));
      expect(merged.map((game) => game.endTime), [
        ...games.map((game) => game.endTime).toList()..sort((a, b) => b.compareTo(a)),
      ]);
    });

    test('keeps the id of a game when the other list gets it', () async {
      final [first] = await merge(const [], [pgnGames.first]);
      final [second] = await merge([games.first], [pgnGames.first]);
      expect(games.first.id, isNot(first.id));
      expect(second.id, first.id);
      // With the details that only this list has.
      expect(second.json['uuid'], games.first.json['uuid']);
      expect((await merge([games.first], const [])).single.id, first.id);
    });

    test('keeps a game that is missing from an older list', () async {
      final [first] = await merge([games.first], const []);
      final [second] = await merge(const [], [pgnGames.first]);
      expect(second.id, first.id);
      expect(second.json['uuid'], games.first.json['uuid']);
    });
  });
}
