import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lichess_mobile/main.dart' as app;
import 'package:lichess_mobile/src/view/chesscom/game_tile.dart';
import 'package:lichess_mobile/src/view/chesscom/local_analysis_status.dart';
import 'package:lichess_mobile/src/widgets/acpl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Goes through the app on a device, with the real chess.com, Lichess and Stockfish.
///
/// Run it with `flutter test integration_test -d <device> --dart-define=PLAYER=<username>`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const player = String.fromEnvironment('PLAYER', defaultValue: 'erik');

  Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 30}) async {
    for (var i = 0; i < seconds * 4; i++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 250));
    }
    fail('Not found after ${seconds}s: $finder');
  }

  /// Prints how far the analysis is, until it is done.
  Future<void> waitForAnalysis(WidgetTester tester, {required int seconds}) async {
    final status = find.byType(LocalAnalysisStatus);
    final bar = find.descendant(of: status, matching: find.byType(LinearProgressIndicator));
    for (var i = 0; i < seconds; i++) {
      // Once it is done, the status goes to the end of the list, out of the screen.
      final progress = bar.evaluate().firstOrNull?.widget;
      if (progress is! LinearProgressIndicator) return;
      if (i % 5 == 0) debugPrint('PROGRESS ${i}s ${progress.value}');
      await tester.pump(const Duration(seconds: 1));
    }
    fail('The analysis did not end');
  }

  /// Leaves the time to take a screenshot, for a script that reads the log.
  Future<void> screenshot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 700));
    debugPrint('SCREENSHOT $name');
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    await tester.pump();
  }

  testWidgets('loads the games of a player and analyses one', (tester) async {
    await app.main();
    await waitFor(tester, find.text('Analyze Chess.com Games with Stockfish'));
    await screenshot(tester, '01-username');

    await tester.enterText(find.byType(TextField), player);
    await tester.tap(find.text('Load Games'));
    await waitFor(tester, find.byType(ChessComGameTile));
    await screenshot(tester, '02-games');

    await tester.tap(find.byType(ChessComGameTile).first);
    await waitFor(tester, find.byType(TabBar));
    await screenshot(tester, '03-board');

    await tester.tap(find.byType(Tab).at(2));
    await waitFor(tester, find.text('Analyze This Game'));
    await screenshot(tester, '04-summary');

    // The simulator only runs debug builds, where Stockfish is many times slower.
    await tester.tap(find.text('Change Analysis Strength'));
    await waitFor(tester, find.text('Quick'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Quick'));
    await screenshot(tester, '04-strength');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await waitFor(tester, find.text('Stockfish 19, 100k nodes per position'));
    await tester.pump(const Duration(seconds: 1));

    final watch = Stopwatch()..start();
    await tester.tap(find.text('Analyze This Game'));
    await waitFor(tester, find.textContaining('Analyzing position'));
    await tester.pump(const Duration(seconds: 2));
    await screenshot(tester, '05-progress');

    await waitForAnalysis(tester, seconds: 240);
    debugPrint('ANALYSED in ${watch.elapsed.inSeconds}s');
    await screenshot(tester, '06-analyzed');
    final list = find.ancestor(of: find.byType(AcplChart), matching: find.byType(Scrollable));
    await tester.scrollUntilVisible(
      find.textContaining('Analysis by Stockfish 19'),
      150,
      scrollable: list.first,
    );
    await screenshot(tester, '07-details');
    await tester.tap(find.byType(Tab).at(1));
    await screenshot(tester, '08-moves');

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('%'), findsWidgets);
    await screenshot(tester, '09-games');
  }, timeout: const Timeout(Duration(minutes: 9)));

  tearDownAll(() => SystemChannels.platform.invokeMethod<void>('HapticFeedback.vibrate'));
}
