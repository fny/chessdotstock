import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/analysis/board_size_toggle_button.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/board_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/games_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/home_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_provider_scope.dart';

void main() {
  final fixture = io.File('test/fixtures/chesscom_games.json').readAsStringSync();
  final games = ((jsonDecode(fixture) as Map<String, dynamic>)['games'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final player = (games.first['white'] as Map<String, dynamic>)['username'] as String;

  Map<ProviderOrFamily, Override> overrides() => {
    httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
      (ref) => FakeHttpClientFactory(
        () => MockClient((request) async {
          final name = player.toLowerCase();
          final root = '/pub/player/$name/games';
          if (request.url.path == '$root/archives') {
            return http.Response('{"archives":["https://api.chess.com$root/2026/11"]}', 200);
          }
          if (request.url.path == '$root/2026/11') {
            return http.Response.bytes(utf8.encode(fixture), 200);
          }
          return http.Response('{"code":0,"message":"User not found."}', 404);
        }),
      ),
    ),
    chessComDatabaseProvider: chessComDatabaseProvider.overrideWith((ref) async {
      final db = await openChessComDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
      ref.onDispose(db.close);
      return db;
    }),
  };

  testWidgets('asks for a username, then shows the games', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ChessComHomeScreen(),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    expect(find.text('Analyze Chess.com Games with Stockfish'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'not a name');
    await tester.tap(find.text('Load games'));
    await tester.pump();
    expect(find.textContaining('A username only has'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.tap(find.text('Load games'));
    await tester.pumpAndSettle();
    expect(find.byType(ChessComGameTile), findsNothing);
    expect(find.textContaining('nobody', findRichText: true), findsWidgets);
    expect(find.text('Load games'), findsOneWidget);

    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Load games'));
    await tester.pumpAndSettle();
    expect(find.byType(ChessComGameTile), findsWidgets);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('switches the player, and can be cancelled', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ChessComHomeScreen(),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Load games'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(GamesScreen)));
    final preferences = container.read(chessComPreferencesProvider.notifier);
    ChessComPrefs prefs() => container.read(chessComPreferencesProvider);
    await preferences.setUsername('other');
    await preferences.setUsername('third');
    await preferences.setUsername(player);
    await tester.pumpAndSettle();

    final name = find.descendant(of: find.byType(PlatformAppBar), matching: find.text(player));
    await tester.tap(name);
    await tester.pumpAndSettle();
    expect(find.text('Switch player'), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    expect(find.text('Switch player'), findsNothing);
    expect(prefs().player, player);
    expect(find.byType(ChessComGameTile), findsWidgets);

    await tester.tap(name);
    await tester.pumpAndSettle();
    await tester.drag(find.text('third'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(prefs().recentUsernames, [player, 'other']);

    // Someone who does not exist keeps the sheet open.
    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();
    expect(find.textContaining('There is no player'), findsOneWidget);

    await tester.tap(find.text('other'));
    await tester.pumpAndSettle();
    expect(find.text('Add player'), findsNothing);
    expect(prefs().player, 'other');

    // From the settings, it goes back to the games.
    await preferences.setUsername('third');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch player'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Add player'));
    await tester.pumpAndSettle();
    expect(find.byType(AppSettingsScreen), findsNothing);
    expect(prefs().player, player);
    expect(find.byType(ChessComGameTile), findsWidgets);
  });

  testWidgets('opens a game at its first move', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: GamesScreen(username: player),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChessComGameTile).first);
    await tester.pumpAndSettle();

    BottomBarButton button(String key) => tester.widget(find.byKey(ValueKey(key)));
    expect(button('goto-previous').onTap, isNull);
    expect(button('goto-next').onTap, isNotNull);
    expect(find.byType(BoardSizeToggleButton), findsNothing);

    await tester.tap(find.byKey(const ValueKey('goto-next')));
    await tester.pumpAndSettle();
    expect(button('goto-previous').onTap, isNotNull);

    expect(find.byIcon(Icons.more_horiz), findsNothing);
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Share the PGN'), findsOneWidget);
    await tester.tapAt(const Offset(200, 500));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Flip board'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Board editor'), findsNothing);
    expect(find.text('Continue from here'), findsNothing);
  });

  testWidgets('shows new games when the app comes back', (tester) async {
    final now = DateTime.now().toUtc();
    final month = '${now.year}/${now.month.toString().padLeft(2, '0')}';
    final root = '/pub/player/${player.toLowerCase()}/games';
    // The list of chess.com does not have the last games yet, but its PGN file does.
    var pgnCount = 1;
    var hasPgn = true;
    String pgn(int index) => (games[index]['pgn'] as String).replaceFirst(
      RegExp(r'\[Link "[^"]*"\]'),
      '[Link "https://www.chess.com/game/live/uuid-$index"]',
    );

    final app = await makeTestProviderScopeApp(
      tester,
      home: GamesScreen(username: player),
      overrides: {
        ...overrides(),
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(
            () => MockClient((request) async {
              final path = request.url.path;
              if (path == '$root/archives') {
                return http.Response('{"archives":["https://api.chess.com$root/$month"]}', 200);
              }
              if (path == '$root/$month') {
                return http.Response.bytes(
                  utf8.encode(
                    jsonEncode({
                      'games': [
                        {...games[0], 'pgn': pgn(0)},
                      ],
                    }),
                  ),
                  200,
                  headers: {'last-modified': 'Thursday, 24-Dec-2026 03:09:41 GMT+0000'},
                );
              }
              if (path == '$root/$month/pgn' && hasPgn) {
                return http.Response.bytes(
                  utf8.encode([for (var i = 0; i < pgnCount; i++) pgn(i)].join('\n\n\n')),
                  200,
                );
              }
              return http.Response('', 404);
            }),
          ),
        ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.byType(ChessComGameTile), findsOneWidget);
    expect(find.textContaining('Chess.com updated this list on Dec 2'), findsOneWidget);

    Future<void> leaveAndComeBack() async {
      for (final state in <AppLifecycleState>[
        .inactive,
        .hidden,
        .paused,
        .hidden,
        .inactive,
        .resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    pgnCount = 3;
    await leaveAndComeBack();
    expect(find.byType(ChessComGameTile), findsNWidgets(3));

    // They stay when the file cannot be had.
    hasPgn = false;
    await leaveAndComeBack();
    expect(find.byType(ChessComGameTile), findsNWidgets(3));
  });

  testWidgets('only has the board settings of an analysis board', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const AppSettingsScreen());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Analysis Level'), findsOneWidget);
    expect(find.text('Source code', skipOffstage: false), findsOneWidget);

    await tester.tap(find.text('Board settings'));
    await tester.pumpAndSettle();
    expect(find.text('Piece animation'), findsOneWidget);
    expect(find.text('Zen mode', skipOffstage: false), findsNothing);
    expect(find.textContaining('Premoves', skipOffstage: false), findsNothing);
    expect(find.text('Chess clock', skipOffstage: false), findsNothing);

    await tester.tap(find.text('Piece animation'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AnalysisBoardSettingsScreen)),
    );
    expect(container.read(boardPreferencesProvider).pieceAnimation, isFalse);
  });

  testWidgets('sets the strength of the analysis', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const PrecomputeSettingsScreen());
    await tester.pumpWidget(app);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PrecomputeSettingsScreen)),
    );
    expect(container.read(precomputePreferencesProvider).strength, PrecomputeStrength.strong);

    await tester.tap(find.text('Quick'));
    await tester.pumpAndSettle();
    expect(container.read(precomputePreferencesProvider).strength, PrecomputeStrength.quick);
    expect(find.text('Custom limit'), findsNothing);

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(SegmentedButton<PrecomputeLimitKind>), 200);
    await tester.tap(find.text(PrecomputeLimitKind.depth.label));
    await tester.pumpAndSettle();
    expect(container.read(precomputePreferencesProvider).limitKind, PrecomputeLimitKind.depth);
  });
}
