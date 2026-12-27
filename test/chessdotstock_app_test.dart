import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/chessdotstock_app.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';

import 'test_provider_scope.dart';

void main() {
  for (final (system, expected) in [
    (const Locale('en', 'GB'), const Locale('en', 'US')),
    (const Locale('en', 'CA'), const Locale('en', 'US')),
    (const Locale('fr', 'FR'), const Locale('fr')),
  ]) {
    testWidgets('is in $expected on a $system phone', (tester) async {
      tester.platformDispatcher.localesTestValue = [system];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(await makeTestProviderScope(tester, child: const ChessdotstockApp()));
      await tester.pump();

      expect(find.text('Analyze Chess.com Games with Stockfish'), findsOneWidget);
      final context = tester.element(find.byType(WelcomeScreen));
      expect(Localizations.localeOf(context), expected);
      if (expected.languageCode == 'en') {
        expect(context.l10n.preferencesGameBehavior, 'Game behavior');
      }
    });
  }
}
