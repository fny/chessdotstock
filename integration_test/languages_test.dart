import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lichess_mobile/main.dart' as app;
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/service/local_analysis_service.dart';
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a few screens in several languages, for a review of the text: see `screens_test.dart`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const player = String.fromEnvironment('PLAYER', defaultValue: 'erik');

  testWidgets('shows screens in several languages', (tester) async {
    Future<void> settle([int milliseconds = 900]) =>
        tester.pump(Duration(milliseconds: milliseconds));

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 80; i++) {
        if (finder.evaluate().isNotEmpty) return;
        await settle(250);
      }
      debugPrint('SCREENSHOT not-found');
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      throw StateError('Not found: $finder');
    }

    Future<void> shot(String name) async {
      await settle();
      debugPrint('SCREENSHOT $name');
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      await settle(100);
    }

    await app.main();
    await waitFor(find.byType(TextField));
    tester.widget<TextField>(find.byType(TextField)).controller!.text = player;
    await settle();
    await tester.tap(find.byType(FilledButton));
    await waitFor(find.byType(ChessComGameTile));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    final preferences = ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(generalPreferencesProvider.notifier);

    // The comments of an analysis, among the moves.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ChessComGameTile).first),
    );
    await container
        .read(precomputePreferencesProvider.notifier)
        .setStrength(PrecomputeStrength.quick);
    final game = tester.widget<ChessComGameTile>(find.byType(ChessComGameTile).first).game;
    container.read(localAnalysisServiceProvider.notifier).analyseNow(game.id);
    while (container.read(localAnalysisServiceProvider).isActive) {
      await settle(250);
    }
    await tester.tap(find.byType(ChessComGameTile).first);
    await waitFor(find.byType(TabBar));
    for (final language in ['ar', 'he', 'fr', 'ko']) {
      await preferences.setLocale(Locale(language));
      await settle(1500);
      await shot('moves-$language');
      await tester.tap(find.byType(Tab).at(2));
      await settle(1500);
      await shot('summary-$language');
      await tester.tap(find.byType(Tab).at(1));
      await settle(1500);
    }
    navigator.pop();
    await settle(1500);

    for (final language in ['ja', 'hi', 'ru', 'hu', 'vi']) {
      await preferences.setLocale(Locale(language));
      await settle(1500);
      await shot('games-$language');
      await tester.tap(find.byType(ChessComGameTile).at(1));
      await settle();
      await waitFor(find.byType(TabBar));
      await tester.tap(find.byType(Tab).at(2));
      await settle(1500);
      await shot('status-$language');
      navigator.pop();
      await settle(1500);
      navigator.push(PrecomputeSettingsScreen.buildRoute()).ignore();
      await settle(1500);
      await shot('level-$language');
      navigator.pop();
      await settle(1500);
    }
    await preferences.setLocale(null);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
