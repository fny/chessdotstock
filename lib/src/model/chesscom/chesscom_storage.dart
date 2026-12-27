import 'dart:convert';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_repository.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

const _kDatabaseName = 'chessdotstock.db';

/// The database of the chess.com games and of their analyses.
///
/// It is separate from the database of the Lichess app, whose entries are deleted after some time.
final chessComDatabaseProvider = FutureProvider<Database>((Ref ref) async {
  final database = await openChessComDatabase(
    databaseFactory,
    join(await getDatabasesPath(), _kDatabaseName),
  );
  ref.onDispose(database.close);
  return database;
}, name: 'ChessComDatabaseProvider');

/// A provider for [ChessComStorage].
final chessComStorageProvider = FutureProvider<ChessComStorage>(
  (Ref ref) async => ChessComStorage(await ref.watch(chessComDatabaseProvider.future)),
  name: 'ChessComStorageProvider',
);

Future<Database> openChessComDatabase(DatabaseFactory factory, String path) => factory.openDatabase(
  path,
  options: OpenDatabaseOptions(
    version: 2,
    onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE game (
          id TEXT NOT NULL,
          username TEXT NOT NULL,
          month TEXT NOT NULL,
          endTime INTEGER NOT NULL,
          data TEXT NOT NULL,
          PRIMARY KEY (id, username)
        )''');
      await db.execute('CREATE INDEX game_by_month ON game (username, month, endTime)');
      await db.execute('''
        CREATE TABLE month (
          username TEXT NOT NULL,
          month TEXT NOT NULL,
          complete INTEGER NOT NULL DEFAULT 0,
          PRIMARY KEY (username, month)
        )''');
      await db.execute('''
        CREATE TABLE analysis (
          id TEXT NOT NULL PRIMARY KEY,
          createdAt INTEGER NOT NULL,
          engine TEXT NOT NULL,
          whiteAccuracy INTEGER,
          blackAccuracy INTEGER,
          data TEXT NOT NULL
        )''');
      await db.execute('''
        CREATE TABLE lichess_import (
          id TEXT NOT NULL PRIMARY KEY,
          lichessId TEXT NOT NULL
        )''');
      await _createAvatarTable(db);
    },
    onUpgrade: (db, oldVersion, _) async {
      if (oldVersion < 2) await _createAvatarTable(db);
    },
  ),
);

Future<void> _createAvatarTable(Database db) => db.execute('''
  CREATE TABLE avatar (
    username TEXT NOT NULL PRIMARY KEY,
    fetchedAt INTEGER NOT NULL,
    data BLOB NOT NULL
  )''');

/// The outline of a [StoredAnalysis].
typedef AnalysisSummary = ({String engine, int? whiteAccuracy, int? blackAccuracy});

/// The complete computer analysis of a game.
@immutable
class const StoredAnalysis({
  /// What made the analysis, to be shown to the user: `Stockfish 19, 1M nodes`.
  required final String engine,

  /// The `analysis`, `players` and `division` fields of a Lichess game export.
  required final List<dynamic> moves,
  required final Map<String, dynamic> white,
  required final Map<String, dynamic> black,
  required final Map<String, dynamic> division,
}) {
  /// Reads the analysis of a game exported by lichess.org, null if it was not analyzed.
  static StoredAnalysis? fromLichessExport(Map<String, dynamic> json, {required String engine}) {
    if (json case {
      'analysis': final List<dynamic> moves,
      'players': {
        'white': {'analysis': final Map<String, dynamic> white},
        'black': {'analysis': final Map<String, dynamic> black},
      },
    }) {
      return StoredAnalysis(
        engine: engine,
        moves: moves,
        white: white,
        black: black,
        division: json['division'] as Map<String, dynamic>? ?? const {},
      );
    }
    return null;
  }

  factory _fromRow(Map<String, dynamic> row) {
    final json = jsonDecode(row['data'] as String) as Map<String, dynamic>;
    return StoredAnalysis(
      engine: row['engine'] as String,
      moves: json['moves'] as List<dynamic>,
      white: json['white'] as Map<String, dynamic>,
      black: json['black'] as Map<String, dynamic>,
      division: json['division'] as Map<String, dynamic>,
    );
  }

  AnalysisSummary get summary => (
    engine: engine,
    whiteAccuracy: white['accuracy'] as int?,
    blackAccuracy: black['accuracy'] as int?,
  );

  /// Adds the analysis to [game], a game in the format of a Lichess export.
  Map<String, dynamic> addTo(Map<String, dynamic> game) {
    final players = game['players'] as Map<String, dynamic>;
    return {
      ...game,
      'analysis': moves,
      'division': division,
      'players': {
        Side.white.name: {...players['white'] as Map<String, dynamic>, 'analysis': white},
        Side.black.name: {...players['black'] as Map<String, dynamic>, 'analysis': black},
      },
    };
  }
}

class const ChessComStorage(final Database _db) {
  /// The known months of games of [username], newest first.
  Future<List<ChessComMonth>> getMonths(String username) async {
    final rows = await _db.query(
      'month',
      columns: ['month'],
      where: 'username = ?',
      whereArgs: [_key(username)],
      orderBy: 'month DESC',
    );
    return rows.map((row) => ChessComMonth.tryParse(row['month']! as String)).nonNulls.toList();
  }

  Future<void> saveMonths(String username, List<ChessComMonth> months) async {
    final batch = _db.batch();
    for (final month in months) {
      batch.insert('month', {
        'username': _key(username),
        'month': month.key,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  /// Whether all the games of [month] are stored.
  Future<bool> isComplete(String username, ChessComMonth month) async {
    final rows = await _db.query(
      'month',
      where: 'username = ? AND month = ? AND complete = 1',
      whereArgs: [_key(username), month.key],
    );
    return rows.isNotEmpty;
  }

  /// The stored games of [username] in [month], newest first.
  Future<List<ChessComGame>> getGames(String username, ChessComMonth month) async {
    final rows = await _db.query(
      'game',
      columns: ['data'],
      where: 'username = ? AND month = ?',
      whereArgs: [_key(username), month.key],
      orderBy: 'endTime DESC',
    );
    return rows.map(_gameFromRow).toList();
  }

  /// Adds the games of the two lists of chess.com to the ones stored for [month], and returns them
  /// all, newest first.
  ///
  /// A game keeps the address, so the id, that it was first stored with: its analysis depends on it.
  Future<List<ChessComGame>> mergeGames(
    String username,
    ChessComMonth month, {
    required List<ChessComGame> games,
    List<ChessComGame> pgnGames = const [],
    required bool complete,
  }) async {
    final urls = {for (final game in await getGames(username, month)) game.link: game.url};
    final links = {...urls.keys, for (final game in games) game.link};
    await saveGames(username, month, [
      for (final game in games)
        if (urls[game.link] case final url? when url != game.url)
          ChessComGame({...game.json, 'url': url})
        else
          game,
      // The other list has more details, such as whether the game was rated.
      for (final game in pgnGames)
        if (!links.contains(game.link)) game,
    ], complete: complete);
    return await getGames(username, month);
  }

  /// Stores the [games] of [month], which is [complete] if there will not be more.
  Future<void> saveGames(
    String username,
    ChessComMonth month,
    List<ChessComGame> games, {
    required bool complete,
  }) => _db.transaction((txn) async {
    final batch = txn.batch();
    for (final game in games) {
      batch.insert('game', {
        'id': game.id.value,
        'username': _key(username),
        'month': month.key,
        'endTime': game.json['end_time'],
        // The moves are there twice: `tcn` is the PGN in another format.
        'data': jsonEncode({...game.json}..remove('tcn')),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    batch.insert('month', {
      'username': _key(username),
      'month': month.key,
      'complete': complete ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await batch.commit(noResult: true);
  });

  Future<ChessComGame?> getGame(GameId id) async {
    final rows = await _db.query(
      'game',
      columns: ['data'],
      where: 'id = ?',
      whereArgs: [id.value],
      limit: 1,
    );
    return rows.isEmpty ? null : _gameFromRow(rows.first);
  }

  Future<Map<GameId, AnalysisSummary>> getAnalysisSummaries() async {
    final rows = await _db.query(
      'analysis',
      columns: ['id', 'engine', 'whiteAccuracy', 'blackAccuracy'],
    );
    return {
      for (final row in rows)
        GameId(row['id']! as String): (
          engine: row['engine']! as String,
          whiteAccuracy: row['whiteAccuracy'] as int?,
          blackAccuracy: row['blackAccuracy'] as int?,
        ),
    };
  }

  Future<StoredAnalysis?> getAnalysis(GameId id) async {
    final rows = await _db.query('analysis', where: 'id = ?', whereArgs: [id.value]);
    return rows.isEmpty ? null : StoredAnalysis._fromRow(rows.first);
  }

  Future<void> saveAnalysis(GameId id, StoredAnalysis analysis) => _db.insert('analysis', {
    'id': id.value,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
    'engine': analysis.engine,
    'whiteAccuracy': analysis.summary.whiteAccuracy,
    'blackAccuracy': analysis.summary.blackAccuracy,
    'data': jsonEncode({
      'moves': analysis.moves,
      'white': analysis.white,
      'black': analysis.black,
      'division': analysis.division,
    }),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// The picture of a player, and when it was downloaded.
  Future<({Uint8List data, DateTime fetchedAt})?> getAvatar(String username) async {
    final rows = await _db.query(
      'avatar',
      where: 'username = ?',
      whereArgs: [username.toLowerCase()],
    );
    if (rows.isEmpty) return null;
    return (
      data: rows.first['data']! as Uint8List,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(rows.first['fetchedAt']! as int),
    );
  }

  Future<void> saveAvatar(String username, Uint8List data) => _db.insert('avatar', {
    'username': username.toLowerCase(),
    'fetchedAt': DateTime.now().millisecondsSinceEpoch,
    'data': data,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> deleteAnalysis(GameId id) =>
      _db.delete('analysis', where: 'id = ?', whereArgs: [id.value]);

  Future<void> deleteAllAnalyses() => _db.delete('analysis');

  /// The id of the game on lichess.org, if it was imported there.
  Future<GameId?> getLichessId(GameId id) async {
    final rows = await _db.query('lichess_import', where: 'id = ?', whereArgs: [id.value]);
    return rows.isEmpty ? null : GameId(rows.first['lichessId']! as String);
  }

  Future<void> saveLichessId(GameId id, GameId lichessId) => _db.insert('lichess_import', {
    'id': id.value,
    'lichessId': lichessId.value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  static String _key(String username) => username.trim().toLowerCase();

  static ChessComGame _gameFromRow(Map<String, dynamic> row) =>
      ChessComGame(jsonDecode(row['data'] as String) as Map<String, dynamic>);
}
