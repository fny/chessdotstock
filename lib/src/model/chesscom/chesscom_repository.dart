import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Client;
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:meta/meta.dart';

const _kHost = 'api.chess.com';

/// The picture that chess.com shows for the players who have not chosen one.
final _defaultAvatar = Uri.https('www.chess.com', '/bundles/web/images/noavatar_l.84a92436.gif');

/// A provider for [ChessComRepository].
final chessComRepositoryProvider = Provider<ChessComRepository>(
  (Ref ref) => ChessComRepository(ref.watch(sessionlessClientProvider)),
  name: 'ChessComRepositoryProvider',
);

/// A month of games: chess.com publishes the games of a player by month.
extension type const ChessComMonth._(({int year, int month}) value) implements Object {
  const new(int year, int month) : value = (year: year, month: month);

  /// Reads a month in the format of [key], or at the end of the address of an archive.
  static ChessComMonth? tryParse(String text) {
    final match = RegExp(r'(\d{4})/(\d{2})$').firstMatch(text);
    if (match == null) return null;
    return ChessComMonth(int.parse(match.group(1)!), int.parse(match.group(2)!));
  }

  /// The month as `2026/01`, which sorts by date.
  String get key => '${value.year}/${value.month.toString().padLeft(2, '0')}';

  /// Whether no game can be added to the month any more.
  bool isOverAt(DateTime date) =>
      // The day of margin is for the caches of chess.com.
      date.toUtc().isAfter(DateTime.utc(value.year, value.month + 1, 2));
}

/// Some games, and when chess.com made the list of them.
typedef ChessComGameList = ({List<ChessComGame> games, DateTime? updatedAt});

/// Raised when there is no player with the given name.
class const ChessComPlayerNotFound(final String username) implements Exception {
  @override
  String toString() => 'There is no player named “$username” on chess.com.';
}

/// Fetches games from the chess.com published-data API.
///
/// The API is public and read-only. Its only rule is to not make requests in parallel.
class ChessComRepository(final Client _client) {
  Future<void> _lastRequest = Future.value();

  /// The months in which [username] finished a game, newest first.
  Future<List<ChessComMonth>> getMonths(String username) => _enqueue(() async {
    try {
      return await _client.readJson(
        Uri.https(_kHost, '/pub/player/${_encode(username)}/games/archives'),
        mapper: (json) =>
            (json['archives'] as List<dynamic>)
                .map((url) => ChessComMonth.tryParse(url as String))
                .nonNulls
                .toList()
              ..sort((a, b) => b.key.compareTo(a.key)),
      );
    } on ServerException catch (e) {
      if (e.statusCode == 404) throw ChessComPlayerNotFound(username);
      rethrow;
    }
  });

  /// The games that [username] finished in [month].
  Future<ChessComGameList> getGames(String username, ChessComMonth month) => _enqueue(() async {
    final response = await _client.readResponse(
      Uri.https(_kHost, '/pub/player/${_encode(username)}/games/${month.key}'),
    );
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return (
      games: [
        for (final game in (json['games'] as List<dynamic>).cast<Map<String, dynamic>>())
          if (ChessComGame.isValid(game)) ChessComGame(game),
      ],
      updatedAt: parseLastModified(response.headers['last-modified']),
    );
  });

  /// The same games as [getGames], from the PGN file of the month.
  ///
  /// Chess.com keeps both lists for some time, and makes them at different moments: each can have
  /// games that the other misses.
  Future<ChessComGameList> getPgnGames(String username, ChessComMonth month) => _enqueue(() async {
    final response = await _client.readResponse(
      Uri.https(_kHost, '/pub/player/${_encode(username)}/games/${month.key}/pgn'),
    );
    return (
      games: ChessComGame.parsePgnFile(utf8.decode(response.bodyBytes)),
      updatedAt: parseLastModified(response.headers['last-modified']),
    );
  });

  /// When [username] finished their last rated game of standard chess, or null if they have none.
  ///
  /// Chess.com updates the statistics of a player right after a game, and the lists of their games
  /// only from time to time: a date that is after the last game of the lists tells that they miss
  /// games.
  Future<DateTime?> getLastGameTime(String username) => _enqueue(
    () => _client.readJson(
      Uri.https(_kHost, '/pub/player/${_encode(username)}/stats'),
      mapper: (json) {
        final dates = [
          for (final key in const ['chess_daily', 'chess_rapid', 'chess_blitz', 'chess_bullet'])
            if (json[key] case {'last': {'date': final int seconds}}) seconds,
        ]..sort();
        return dates.isEmpty
            ? null
            : DateTime.fromMillisecondsSinceEpoch(dates.last * 1000, isUtc: true).toLocal();
      },
    ),
  );

  /// Reads the dates of chess.com: `Sunday, 27-Dec-2026 03:09:41 GMT+0000`.
  @visibleForTesting
  static DateTime? parseLastModified(String? header) {
    const months = 'JanFebMarAprMayJunJulAugSepOctNovDec';
    final match = RegExp(r'(\d{2})[- ]([A-Z][a-z]{2})[- ](\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT')
        .firstMatch(header ?? '');
    if (match == null) return null;
    final [day, year, hour, minute, second] = [
      for (final group in [1, 3, 4, 5, 6]) int.parse(match.group(group)!),
    ];
    final month = months.indexOf(match.group(2)!) ~/ 3 + 1;
    return DateTime.utc(year, month, day, hour, minute, second).toLocal();
  }

  /// The picture of [username], or the default one of chess.com if there is none.
  Future<Uint8List> getAvatar(String username) => _enqueue(() async {
    final uri = await _client.readJson(
      Uri.https(_kHost, '/pub/player/${_encode(username)}'),
      mapper: (json) => switch (json['avatar']) {
        final String url => Uri.parse(url),
        _ => _defaultAvatar,
      },
    );
    try {
      return await _client.readBytes(uri);
    } catch (_) {
      // The image server sometimes refuses a request, and accepts the next one.
      return await _client.readBytes(uri);
    }
  });

  String _encode(String username) => username.trim().toLowerCase();

  /// Runs [request] once the previous ones are done.
  Future<T> _enqueue<T>(Future<T> Function() request) {
    final result = _lastRequest.then((_) => request());
    _lastRequest = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
