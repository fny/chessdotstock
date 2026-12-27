import 'dart:convert';
import 'dart:io' as io;

import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game_converter.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final fixture = jsonDecode(
    io.File('test/fixtures/chesscom_games.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final games = (fixture['games'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(ChessComGame.new)
      .toList();

  ExportedGame convert(ChessComGame game) =>
      ExportedGame.fromServerJson(chessComGameToLichessJson(game));

  for (final (i, game) in games.indexed) {
    test('converts game $i: ${game.timeControl}, ${game.white.result}-${game.black.result}', () {
      final converted = convert(game);

      expect(converted.id, game.id);
      expect(converted.id.isLocal, isTrue);
      expect(converted.meta.variant, game.variant);
      expect(converted.meta.rated, game.rated);
      expect(converted.meta.speed, game.timeClass.speed);
      expect(converted.winner, game.winner);
      expect(converted.white.name, game.white.username);
      expect(converted.black.rating, game.black.rating);
      expect(converted.playersAnalysis, isNull);
      // Chess.com gives the last position: getting there proves that every move was read.
      expect(converted.lastPosition.board.fen, game.finalFen!.split(' ').first);
      if (game.timeClass != ChessComTimeClass.daily) {
        expect(converted.clocks, hasLength(converted.steps.length - 1));
      }
      expect(converted.makePgn(), contains('[Site "Chess.com"]'));
    });
  }

  test('maps the ways a game can end', () {
    GameStatus statusOf(String white, String black) => convert(
      ChessComGame({
        ...games.first.json,
        'white': {'username': 'a', 'rating': 1, 'result': white},
        'black': {'username': 'b', 'rating': 1, 'result': black},
      }),
    ).status;

    expect(statusOf('win', 'checkmated'), GameStatus.mate);
    expect(statusOf('resigned', 'win'), GameStatus.resign);
    expect(statusOf('win', 'timeout'), GameStatus.outoftime);
    expect(statusOf('abandoned', 'win'), GameStatus.timeout);
    expect(statusOf('stalemate', 'stalemate'), GameStatus.stalemate);
    expect(statusOf('repetition', 'repetition'), GameStatus.draw);
    expect(statusOf('timevsinsufficient', 'timevsinsufficient'), GameStatus.outoftime);
    expect(statusOf('something', 'new'), GameStatus.unknownFinish);
  });

  test('reads time controls', () {
    ChessComGame game(String timeControl) =>
        ChessComGame({...games.first.json, 'time_control': timeControl});

    expect(game('180+2').clock, (initial: 180, increment: 2));
    expect(game('180+2').clockLabel(l10n), '3+2');
    expect(game('600').clockLabel(l10n), '10+0');
    expect(game('30').clockLabel(l10n), '½+0');
    expect(game('1/259200').daysPerTurn, 3);
    expect(game('1/259200').clockLabel(l10n), '3 days');
    expect(game('1/86400').clockLabel(l10n), '1 day');
    expect(ChessComTimeClass.daily.speed, Speed.correspondence);
  });

  test('refuses the variants that Lichess does not have', () {
    final bughouse = ChessComGame({...games.first.json, 'rules': 'bughouse'});
    expect(bughouse.variant, isNull);
    expect(() => chessComGameToLichessJson(bughouse), throwsA(isA<UnsupportedChessComGame>()));
  });

  test('refuses a game with an illegal move', () {
    final broken = ChessComGame({...games.first.json, 'pgn': '1. e4 e5 2. Ke4 *'});
    expect(() => chessComGameToLichessJson(broken), throwsA(isA<UnsupportedChessComGame>()));
  });

  test('gives a game the same id every time', () {
    const url = 'https://www.chess.com/game/live/123456789';
    expect(chessComGameId(url), chessComGameId(url));
    expect(chessComGameId(url), isNot(chessComGameId('${url}0')));
    expect(chessComGameId(url).value, matches(RegExp(r'^_[0-9a-zA-Z]{7}$')));
  });

  test('keeps the start position of a chess960 game', () {
    final game = games.firstWhere((game) => game.variant == Variant.chess960);
    expect(convert(game).initialPosition.fen, isNot(kInitialFEN));
  });

  test('converts every game of a file', () {
    final all =
        (jsonDecode(io.File(io.Platform.environment['CHESSCOM_GAMES']!).readAsStringSync())
                as Map<String, dynamic>)['games']
            as List<dynamic>;
    var converted = 0;
    for (final json in all.cast<Map<String, dynamic>>()) {
      final game = ChessComGame(json);
      if (game.variant == null) continue;
      expect(convert(game).lastPosition.board.fen, game.finalFen!.split(' ').first);
      converted++;
    }
    expect(converted, greaterThan(0));
  }, skip: !io.Platform.environment.containsKey('CHESSCOM_GAMES'));
}
