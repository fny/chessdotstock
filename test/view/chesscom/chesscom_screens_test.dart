import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_game.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/chesscom/stored_analyses.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/analysis/board_size_toggle_button.dart';
import 'package:lichess_mobile/src/view/analysis/server_analysis.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/board_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/games_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/home_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/local_analysis_status.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';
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

  // The tests that wait for the database let the platform answer too: without this, the screen
  // wake lock, which has no platform in tests, fails.
  setUp(() {
    for (final method in ['toggle', 'isEnabled']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$method',
        (message) async => const StandardMessageCodec().encodeMessage(<Object?>[
          if (method == 'isEnabled') false else null,
        ]),
      );
    }
  });

  testWidgets('asks for a username, then shows the games', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const ChessComHomeScreen(),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    expect(find.text('Analyze Chess.com Games with Stockfish'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'not a name');
    await tester.tap(find.text('Load Games'));
    await tester.pump();
    expect(find.textContaining('A username only has'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.tap(find.text('Load Games'));
    await tester.pumpAndSettle();
    expect(find.byType(ChessComGameTile), findsNothing);
    expect(find.textContaining('nobody', findRichText: true), findsWidgets);
    expect(find.text('Load Games'), findsOneWidget);

    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Load Games'));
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
    await tester.tap(find.text('Load Games'));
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
    expect(find.text('Switch Player'), findsOneWidget);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    expect(find.text('Switch Player'), findsNothing);
    expect(prefs().player, player);
    expect(find.byType(ChessComGameTile), findsWidgets);

    await tester.tap(name);
    await tester.pumpAndSettle();
    await tester.drag(find.text('third'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(prefs().recentUsernames, [player, 'other']);

    // Someone who does not exist keeps the sheet open.
    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.tap(find.text('Add Player'));
    await tester.pumpAndSettle();
    expect(find.textContaining('There is no player'), findsOneWidget);

    await tester.tap(find.text('other'));
    await tester.pumpAndSettle();
    expect(find.text('Add Player'), findsNothing);
    expect(prefs().player, 'other');

    // From the settings, it goes back to the games.
    await preferences.setUsername('third');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch Player'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Add Player'));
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
    expect(find.text('Share PGN'), findsOneWidget);
    await tester.tapAt(const Offset(200, 500));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.line_horizontal_3));
    await tester.pumpAndSettle();
    expect(find.text('Flip Board'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Board editor'), findsNothing);
    expect(find.text('Continue from here'), findsNothing);
  });

  testWidgets('the Analyze button analyzes the game, then asks for the strength of a new run', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: GamesScreen(username: player),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChessComGameTile).first);
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(AnalysisScreen)));
    container.read(localAnalysisServiceProvider.notifier).start();
    final id = tester.widget<AnalysisScreen>(find.byType(AnalysisScreen)).options.gameId!;
    expect(container.read(storedAnalysesProvider).value?[id], isNull);
    expect(find.byType(ServerAnalysisSummary).hitTestable(), findsNothing);

    await tester.tap(find.byKey(const ValueKey('analyze-game')));
    // The analysis started at once.
    expect(container.read(localAnalysisServiceProvider).running?.gameId, id);
    // The database answers outside the clock of the test.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(container.read(storedAnalysesProvider).value?[id], isNotNull);
    // A check mark on the button says so.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('analyze-game')),
        matching: find.byIcon(CupertinoIcons.checkmark_circle_fill),
      ),
      findsOneWidget,
    );
    // The tab of the analysis is the one on the screen.
    expect(find.byType(ServerAnalysisSummary).hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Reanalyze'),
      200,
      scrollable: find
          .descendant(of: find.byType(ServerAnalysisSummary), matching: find.byType(Scrollable))
          .first,
    );
    expect(find.text('Get the Analysis from Lichess'), findsNothing);

    // With an analysis, the button asks for the strength of another one. So does a long press.
    await tester.tap(find.byKey(const ValueKey('analyze-game')));
    await tester.pumpAndSettle();
    expect(find.text('Maximum'), findsOneWidget);
    // The sheet says what it is for: the link under the analysis has the same name.
    expect(find.text('Reanalyze'), findsNWidgets(2));
    expect(find.text('Strength'), findsNothing);
    // Each strength says what it costs, and the one of this analysis has a check mark.
    expect(find.text('100k nodes per position'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.checkmark_alt), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(find.text('Maximum'), findsNothing);
    await tester.longPress(find.byKey(const ValueKey('analyze-game')));
    await tester.pumpAndSettle();
    expect(find.text('Maximum'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    // For the timers of the live engine to end.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Reanalyze asks for the strength, then analyzes the game again', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: GamesScreen(username: player),
      overrides: overrides(),
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(GamesScreen)));
    final id = chessComGameId(games.first['url'] as String);
    await tester.runAsync(
      () => container
          .read(storedAnalysesProvider.notifier)
          .add(
            id,
            const StoredAnalysis(
              engine: 'Stockfish 19, 1M nodes per position',
              moves: [],
              white: {},
              black: {},
              division: {},
            ),
          ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => Scaffold(body: LocalAnalysisStatus(gameId: id)),
          ),
        );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reanalyze'));
    await tester.pumpAndSettle();
    for (final level in ['Quick', 'Standard', 'Advanced', 'Deep', 'Maximum']) {
      expect(find.text(level), findsOneWidget);
    }
    expect(find.text('Custom'), findsNothing);

    await tester.tap(find.text('Quick'));
    // The database answers outside the clock of the test.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(container.read(precomputePreferencesProvider).strength, PrecomputeStrength.quick);
    // The new analysis, at the level that was chosen, replaced the old one.
    expect(
      container.read(storedAnalysesProvider).value?[id]?.engine,
      'Stockfish 19, 100k nodes per position',
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('shows new games when the app comes back', (tester) async {
    final now = DateTime.now().toUtc();
    final month = '${now.year}/${now.month.toString().padLeft(2, '0')}';
    final root = '/pub/player/${player.toLowerCase()}/games';
    // The list of chess.com does not have the last games yet, but its PGN file does.
    var pgnCount = 1;
    var hasPgn = true;
    // When the statistics of the player say that they finished their last game.
    int? lastGameSeconds;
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
              if (path == '/pub/player/${player.toLowerCase()}/stats' && lastGameSeconds != null) {
                return http.Response(
                  jsonEncode({
                    'chess_blitz': {
                      'last': {'rating': 900, 'date': lastGameSeconds - 100000},
                    },
                    'chess_rapid': {
                      'last': {'rating': 800, 'date': lastGameSeconds},
                    },
                    'tactics': <String, dynamic>{},
                  }),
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
    expect(find.textContaining('Last updated by Chess.com: Dec 2'), findsOneWidget);
    // Without the statistics, the notice only says that games can be late.
    const lateNotice = 'New games can take an hour or more to appear.';
    const missingNotice = 'Chess.com has not published the newest games yet.';
    expect(find.textContaining(lateNotice), findsOneWidget);
    expect(find.textContaining(missingNotice), findsNothing);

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

    // The player finished a game that no list has.
    final lastListed = [for (var i = 0; i < 3; i++) games[i]['end_time'] as int].reduce(max);
    lastGameSeconds = lastListed + 3600;
    await leaveAndComeBack();
    expect(find.byType(ChessComGameTile), findsOneWidget);
    expect(find.textContaining(missingNotice), findsOneWidget);
    expect(find.textContaining(lateNotice), findsNothing);

    pgnCount = 3;
    await leaveAndComeBack();
    expect(find.byType(ChessComGameTile), findsNWidgets(3));
    expect(find.textContaining(missingNotice), findsOneWidget);

    // The lists have the last game of the statistics.
    lastGameSeconds = lastListed;
    await leaveAndComeBack();
    expect(find.textContaining(lateNotice), findsOneWidget);
    expect(find.textContaining(missingNotice), findsNothing);

    // They stay when the file cannot be had.
    hasPgn = false;
    await leaveAndComeBack();
    expect(find.byType(ChessComGameTile), findsNWidgets(3));
  });

  testWidgets('a long press on Switch Player previews the start screen and clears the players', (
    tester,
  ) async {
    final app = await makeTestProviderScopeApp(tester, home: const AppSettingsScreen());
    await tester.pumpWidget(app);
    final container = ProviderScope.containerOf(tester.element(find.byType(AppSettingsScreen)));
    final preferences = container.read(chessComPreferencesProvider.notifier);
    await preferences.setUsername('first');
    await preferences.setUsername('second');
    await preferences.setUsername('current');
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Switch Player'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home Screen'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // The preview can be left, and changes nothing.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(container.read(chessComPreferencesProvider).recentUsernames, [
      'current',
      'second',
      'first',
    ]);

    await tester.longPress(find.text('Switch Player'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    // The player whose games are shown stays.
    expect(container.read(chessComPreferencesProvider).username, 'current');
    expect(container.read(chessComPreferencesProvider).recentUsernames, ['current']);
  });

  testWidgets('only has the board settings of an analysis board', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const AppSettingsScreen());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Game Analysis'), findsOneWidget);
    expect(find.text('Source Code', skipOffstage: false), findsOneWidget);

    await tester.tap(find.text('Board Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Piece Animation'), findsOneWidget);
    expect(find.text('Zen mode', skipOffstage: false), findsNothing);
    expect(find.textContaining('Premoves', skipOffstage: false), findsNothing);
    expect(find.text('Chess clock', skipOffstage: false), findsNothing);

    await tester.tap(find.text('Piece Animation'));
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
    expect(container.read(precomputePreferencesProvider).strength, PrecomputeStrength.advanced);

    await tester.tap(find.text('Quick'));
    await tester.pumpAndSettle();
    expect(container.read(precomputePreferencesProvider).strength, PrecomputeStrength.quick);
    expect(find.text('Custom Limit'), findsNothing);

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(SegmentedButton<PrecomputeLimitKind>), 200);
    await tester.tap(find.text('Depth'));
    await tester.pumpAndSettle();
    expect(container.read(precomputePreferencesProvider).limitKind, PrecomputeLimitKind.depth);
  });
}
