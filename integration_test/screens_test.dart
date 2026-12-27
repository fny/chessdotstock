import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lichess_mobile/main.dart' as app;
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/local_analysis_status.dart';
import 'package:lichess_mobile/src/widgets/acpl_chart.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Goes through every screen, for a review of the design: a script that reads the log takes the
/// screenshots. A step that fails is logged, and does not stop the others.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const player = String.fromEnvironment('PLAYER', defaultValue: 'erik');

  testWidgets('shows every screen', (tester) async {
    Future<void> settle([int milliseconds = 900]) =>
        tester.pump(Duration(milliseconds: milliseconds));

    Future<void> waitFor(Finder finder, {int seconds = 30}) async {
      for (var i = 0; i < seconds * 4; i++) {
        if (finder.evaluate().isNotEmpty) return;
        await settle(250);
      }
      throw StateError('Not found: $finder');
    }

    Future<void> shot(String name) async {
      await settle();
      debugPrint('SCREENSHOT $name');
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      await settle(100);
    }

    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
      } catch (e) {
        debugPrint('STEP FAILED $name: ${'$e'.split('\n').first}');
      }
    }

    NavigatorState navigator() => tester.state<NavigatorState>(find.byType(Navigator).first);
    Future<void> back() async {
      navigator().pop();
      await settle();
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder, seconds: 8);
      await tester.tap(finder.first);
      await settle();
    }

    Future<void> scrollDown([double by = 1500]) async {
      await tester.drag(find.byType(ListView).last, Offset(0, -by));
      await settle();
    }

    Future<void> openSettings() => tap(find.byIcon(Icons.settings_outlined));

    await app.main();
    await waitFor(find.byType(TextField));
    await shot('01-username');

    await step('unknown player', () async {
      await tester.enterText(find.byType(TextField), 'nobody-has-this-name-x');
      await tap(find.text('Load games'));
      await waitFor(find.textContaining('There is no player'));
      await shot('02-unknown-player');
    });

    // Typing does not reach the field again after it was disabled by the previous search.
    tester.widget<TextField>(find.byType(TextField)).controller!.text = player;
    await settle();
    await tap(find.text('Load games'));
    await waitFor(find.byType(ChessComGameTile));
    await settle(2500);
    await shot('03-games');

    await step('filter', () async {
      await tap(find.text('Blitz'));
      await settle(2500);
      await shot('04-blitz');
      await tap(find.text('All'));
    });
    await step('long press', () async {
      await tester.longPress(find.byType(ChessComGameTile).at(1));
      await shot('05-long-press');
      await tap(find.text('Analyze this game'));
      await tester.longPress(find.byType(ChessComGameTile).at(2));
      await settle();
      await tap(find.text('Analyze this game'));
      await shot('06-queue');
      await tap(find.text('Stop'));
    });

    await tap(find.byType(ChessComGameTile));
    await waitFor(find.byType(TabBar));
    await settle(2500);
    await shot('07-game-start');
    await step('moves', () async {
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('goto-next')));
        await settle(300);
      }
      await settle(2500);
      await shot('08-game-moves');
      await tap(find.byType(Tab).at(0));
      await settle(2500);
      await shot('09-explorer');
    });
    await step('summary', () async {
      await tap(find.byType(Tab).at(2));
      await shot('10-before-analysis');
      await tap(find.text('Analyze this game'));
      await settle(2000);
      await shot('11-progress');
      final bar = find.descendant(
        of: find.byType(LocalAnalysisStatus),
        matching: find.byType(LinearProgressIndicator),
      );
      for (var i = 0; i < 150 && bar.evaluate().isNotEmpty; i++) {
        await settle(1000);
      }
      await shot('12-summary');
      final list = find.ancestor(of: find.byType(AcplChart), matching: find.byType(Scrollable));
      await tester.drag(list.first, const Offset(0, -260));
      await shot('13-summary-middle');
      await tester.dragFrom(const Offset(200, 740), const Offset(0, -1500));
      await shot('14-summary-end');
      await tap(find.byType(Tab).at(1));
      await shot('15-analyzed-moves');
    });
    await step('game menus', () async {
      await tap(find.byIcon(Icons.menu));
      await shot('16-bottom-menu');
      await back();
      await tap(find.byIcon(Icons.ios_share_outlined));
      await shot('17-top-menu');
      await tester.tapAt(const Offset(200, 600));
      await settle();
    });
    await step('mistakes', () async {
      await tap(find.byIcon(Icons.menu));
      await tap(find.text('Learn from your mistakes'));
      await settle(2500);
      await shot('18-mistakes');
      await back();
    });
    await step('leave the game', () async {
      navigator().popUntil((route) => route.isFirst);
      await settle();
      await shot('19-games-analyzed');
    });

    await step('settings', () async {
      await openSettings();
      await shot('20-settings');
      await scrollDown();
      await shot('21-settings-end');
      await tester.drag(find.byType(ListView).last, const Offset(0, 1500));
      await settle();
    });
    await step('analysis level', () async {
      await tap(find.text('Analysis Level'));
      await shot('22-level');
      await scrollDown();
      await shot('23-level-end');
      await tester.drag(find.byType(ListView).last, const Offset(0, 1500));
      await settle();
      await tap(find.text('Custom'));
      await scrollDown(330);
      await shot('24-level-custom');
      await back();
    });
    for (final (name, label) in [
      ('25-engine', 'Analysis board engine'),
      ('26-board', 'Board settings'),
      ('27-theme', 'Theme'),
      ('28-sound', 'Sound'),
    ]) {
      await step(name, () async {
        await tap(find.text(label));
        await settle(1500);
        await shot(name);
        await scrollDown();
        await shot('$name-end');
        await back();
      });
    }
    await step('languages', () async {
      await tap(find.text('Language'));
      await shot('31-languages');
      await tester.ensureVisible(find.text('Deutsch'));
      await tap(find.text('Deutsch'));
      await back();
      await shot('32-settings-german');
      final preferences = ProviderScope.containerOf(tester.element(find.byType(AppSettingsScreen)))
          .read(generalPreferencesProvider.notifier);
      await back();
      await tap(find.byType(ChessComGameTile).first);
      await settle(3000);
      await shot('33-game-german');
      await preferences.setLocale(const Locale('ar'));
      await settle(1500);
      await shot('34-game-arabic');
      await back();
      await shot('35-games-arabic');
      await preferences.setLocale(null);
      await settle();
      await openSettings();
    });
    await step('change player', () async {
      await tap(find.text('Switch player'));
      await shot('29-recent-players');
      await tap(find.byType(TextField));
      await settle(1500);
      await shot('30-keyboard');
    });
    expect(find.byType(BottomBar), findsNothing);
  }, timeout: const Timeout(Duration(minutes: 9)));
}
