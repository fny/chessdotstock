import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:meta/meta.dart';

/// The time classes of chess.com, with the Lichess speed they are shown as.
enum ChessComTimeClass(final Speed speed) {
  bullet(Speed.bullet),
  blitz(Speed.blitz),
  rapid(Speed.rapid),
  daily(Speed.correspondence);

  String label(AppLocalizations l10n) => switch (this) {
    // Not "Correspondence", which is the name on Lichess.
    daily => l10n.appDaily,
    _ => speed.label(l10n),
  };
}

/// A player of a [ChessComGame].
typedef ChessComPlayer = ({String username, int? rating, String result});

/// A game as returned by the chess.com published-data API.
///
/// See https://www.chess.com/news/view/published-data-api
@immutable
class const ChessComGame(final Map<String, dynamic> json) {
  /// Whether [json] has everything the app needs from a game.
  static bool isValid(Map<String, dynamic> json) =>
      json['url'] is String &&
      json['pgn'] is String &&
      json['end_time'] is int &&
      json['white'] is Map<String, dynamic> &&
      json['black'] is Map<String, dynamic>;

  /// Reads the games of a PGN file of chess.com, skipping the ones that miss something.
  static List<ChessComGame> parsePgnFile(String file) => [
    for (final pgn in file.replaceAll('\r\n', '\n').split(RegExp(r'\n(?=\[Event ")')))
      ?_tryParsePgn(pgn.trim()),
  ];

  /// Reads a game from its PGN, in the format of the rest of the API.
  static ChessComGame? _tryParsePgn(String pgn) {
    final tags = {
      for (final match in RegExp(r'^\[(\w+) "(.*)"\]$', multiLine: true).allMatches(pgn))
        match.group(1)!: match.group(2)!,
    };
    final endTime = DateTime.tryParse(
      '${tags['EndDate']?.replaceAll('.', '-')}T${tags['EndTime']}Z',
    );
    if (tags
        case {
          'Link': final link,
          'White': final white,
          'Black': final black,
          'Result': final result,
        }
        when endTime != null) {
      final timeControl = tags['TimeControl'];
      final lost = _resultOf(tags['Termination'] ?? '');
      Map<String, dynamic> player(String name, String? rating, {required bool isWinner}) => {
        'username': name,
        'rating': ?int.tryParse(rating ?? ''),
        'result': isWinner ? 'win' : lost,
      };
      return ChessComGame({
        'url': link,
        'pgn': pgn,
        'end_time': endTime.millisecondsSinceEpoch ~/ 1000,
        // The PGN does not tell, and nearly all the games are.
        'rated': true,
        'time_control': ?timeControl,
        'time_class': _timeClassOf(timeControl ?? '').name,
        'rules': switch (tags['Variant']?.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '')) {
          null || 'standard' => 'chess',
          '3check' => 'threecheck',
          final variant => variant,
        },
        'initial_setup': ?tags['FEN'],
        'fen': ?tags['CurrentPosition'],
        'white': player(white, tags['WhiteElo'], isWinner: result == '1-0'),
        'black': player(black, tags['BlackElo'], isWinner: result == '0-1'),
      });
    }
    return null;
  }

  /// The result of the player who did not win, from the way the game ended.
  static String _resultOf(String termination) => switch (termination) {
    _ when termination.endsWith('by checkmate') => 'checkmated',
    _ when termination.endsWith('by resignation') => 'resigned',
    _ when termination.endsWith('on time') => 'timeout',
    _ when termination.endsWith('abandoned') => 'abandoned',
    _ when termination.endsWith('by agreement') => 'agreed',
    _ when termination.endsWith('by repetition') => 'repetition',
    _ when termination.endsWith('by stalemate') => 'stalemate',
    _ when termination.endsWith('by timeout vs insufficient material') => 'timevsinsufficient',
    _ when termination.endsWith('by insufficient material') => 'insufficient',
    _ when termination.endsWith('by 50-move rule') => '50move',
    _ => '',
  };

  static ChessComTimeClass _timeClassOf(String timeControl) {
    if (timeControl.contains('/')) return ChessComTimeClass.daily;
    final [initial, ...increment] = timeControl.split('+').map(int.tryParse).toList();
    return switch ((initial ?? 600) + 40 * (increment.firstOrNull ?? 0)) {
      < 180 => ChessComTimeClass.bullet,
      < 600 => ChessComTimeClass.blitz,
      _ => ChessComTimeClass.rapid,
    };
  }

  /// The address of the game in its PGN, which is the same wherever the game comes from.
  ///
  /// [url] is not: chess.com has two addresses for each game.
  String get link => _pgnTag('Link') ?? url;

  /// The page of the game on chess.com.
  String get url => json['url'] as String;

  String get pgn => json['pgn'] as String;

  /// The id of the game in the app.
  GameId get id => chessComGameId(url);

  DateTime get endTime =>
      DateTime.fromMillisecondsSinceEpoch((json['end_time'] as int) * 1000, isUtc: true).toLocal();

  bool get rated => json['rated'] as bool? ?? false;

  ChessComPlayer get white => _playerOf(Side.white);
  ChessComPlayer get black => _playerOf(Side.black);

  ChessComPlayer playerOf(Side side) => side == Side.white ? white : black;

  ChessComTimeClass get timeClass =>
      ChessComTimeClass.values.asNameMap()[json['time_class']] ?? ChessComTimeClass.rapid;

  /// The raw time control: `180+2`, `600`, or `1/86400` for one day per move.
  String get timeControl => json['time_control'] as String? ?? '-';

  /// The position the game started from, if it was not the usual one.
  String? get initialFen => switch (json['initial_setup']) {
    final String fen when fen.isNotEmpty && fen != kInitialFEN => fen,
    _ => null,
  };

  /// The position the game ended in.
  String? get finalFen => json['fen'] as String?;

  /// The Lichess variant of the game, null if Lichess does not have it (e.g. bughouse).
  Variant? get variant => switch (json['rules']) {
    'chess' || null => initialFen == null ? Variant.standard : Variant.fromPosition,
    'chess960' => Variant.chess960,
    'crazyhouse' => Variant.crazyhouse,
    'kingofthehill' => Variant.kingOfTheHill,
    'threecheck' => Variant.threeCheck,
    _ => null,
  };

  Side? get winner => white.result == 'win'
      ? Side.white
      : black.result == 'win'
      ? Side.black
      : null;

  /// The side played by [username], white if they did not play the game.
  Side sideOf(String username) =>
      black.username.toLowerCase() == username.toLowerCase() ? Side.black : Side.white;

  /// The name of the opening, read off the address of its page on chess.com.
  String? get openingName {
    final slug = switch (json['eco'] ?? _pgnTag('ECOUrl')) {
      final String url when url.contains('/openings/') => url.split('/openings/').last,
      _ => null,
    };
    if (slug == null) return null;
    // The moves that follow the name: `Reti-Opening-Kings-Indian-Attack-2...d6-3.Bg2`.
    final name = slug.split(RegExp(r'-(?=\d+\.)|\.\.\.')).first.replaceAll('-', ' ').trim();
    return name.isEmpty || name == 'Undefined' ? null : name;
  }

  String? get eco => _pgnTag('ECO');

  /// The time control as it is usually written: `3+2`, `10+0`, `½+0` or `3 days/move`.
  String clockLabel(AppLocalizations l10n) {
    if (daysPerTurn case final days?) return l10n.nbDays(days);
    if (clock case (:final initial, :final increment)?) {
      final minutes = switch (initial) {
        15 => '¼',
        30 => '½',
        45 => '¾',
        _ when initial % 60 == 0 => '${initial ~/ 60}',
        _ => (initial / 60).toStringAsFixed(1),
      };
      return '$minutes+$increment';
    }
    return timeClass.label(l10n);
  }

  /// The clock of a live game, in seconds.
  ({int initial, int increment})? get clock {
    final match = RegExp(r'^(\d+)(?:\+(\d+))?$').firstMatch(timeControl);
    if (match == null) return null;
    return (initial: int.parse(match.group(1)!), increment: int.parse(match.group(2) ?? '0'));
  }

  int? get daysPerTurn {
    final match = RegExp(r'^\d+/(\d+)$').firstMatch(timeControl);
    if (match == null) return null;
    final days = int.parse(match.group(1)!) ~/ Duration.secondsPerDay;
    return days < 1 ? 1 : days;
  }

  /// When the game started, or [endTime] if it is not known.
  DateTime get startTime {
    if (json['start_time'] case final int seconds) {
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true).toLocal();
    }
    final date = _pgnTag('UTCDate')?.replaceAll('.', '-');
    final time = _pgnTag('UTCTime');
    return DateTime.tryParse('${date}T${time}Z')?.toLocal() ?? endTime;
  }

  String? _pgnTag(String name) => RegExp('\\[$name "([^"]*)"\\]').firstMatch(pgn)?.group(1);

  ChessComPlayer _playerOf(Side side) {
    final player = json[side.name] as Map<String, dynamic>;
    return (
      username: player['username'] as String? ?? '?',
      rating: player['rating'] as int?,
      result: player['result'] as String? ?? '',
    );
  }
}

/// The id, in the app, of the chess.com game at [url].
///
/// It is derived from the address of the game, so that it stays the same whenever the game is
/// fetched again: see `ChessComStorage.mergeGames` for the games that have two addresses.
GameId chessComGameId(String url) {
  const alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  final digest = sha256.convert(utf8.encode(url)).bytes;
  return GameId.local(
    String.fromCharCodes([
      // Two bytes for each character, so that they are all (nearly) as likely.
      for (var i = 0; i < 7; i++)
        alphabet.codeUnitAt((digest[2 * i] * 256 + digest[2 * i + 1]) % alphabet.length),
    ]),
  );
}
