import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/chessdotstock_app.dart';
import 'package:lichess_mobile/src/intl.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/language_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';

import 'test_provider_scope.dart';

void main() {
  for (final (system, expected) in [
    (const Locale('en', 'GB'), const Locale('en')),
    (const Locale('en', 'CA'), const Locale('en')),
    (const Locale('fr', 'FR'), const Locale('fr')),
  ]) {
    testWidgets('is in $expected on a $system phone', (tester) async {
      tester.platformDispatcher.localesTestValue = [system];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(await makeTestProviderScope(tester, child: const ChessdotstockApp()));
      await tester.pump();

      expect(find.text(lookupAppLocalizations(expected).appTitle), findsOneWidget);
      final context = tester.element(find.byType(WelcomeScreen));
      expect(Localizations.localeOf(context), expected);
      if (expected.languageCode == 'en') {
        expect(context.l10n.appTitle, 'Analyze Chess.com Games with Stockfish');
      }
    });
  }

  testWidgets('every language shows the settings, dates and numbers', (tester) async {
    addTearDown(() => Intl.defaultLocale = null);
    await tester.pumpWidget(await makeTestProviderScope(tester, child: const ChessdotstockApp()));
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(WelcomeScreen)));
    appNavigatorKey.currentState!.push(AppSettingsScreen.buildRoute());
    await tester.pumpAndSettle();

    for (final locale in AppLocalizations.supportedLocales) {
      await container.read(generalPreferencesProvider.notifier).setLocale(locale);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: '$locale');
      final context = tester.element(find.byType(AppSettingsScreen));
      expect(Localizations.localeOf(context), locale);
      expect(find.text(localeName(locale)), findsOneWidget);
      expect(localeName(locale), isNot(locale.toString()));
      expect(find.text(lookupAppLocalizations(locale).appBoardTheme), findsOneWidget);
      expect(DateFormat.yMMMd().format(DateTime(2026, 12, 27)), isNotEmpty, reason: '$locale');
      expect(NumberFormat.compact().format(12345), isNotEmpty, reason: '$locale');
      expect(
        GeneralPrefs.fromJson(container.read(generalPreferencesProvider).toJson()).locale,
        locale,
      );
    }
  });

  testWidgets('the language is chosen in the settings, and can follow the device again', (
    tester,
  ) async {
    addTearDown(() => Intl.defaultLocale = null);
    await tester.pumpWidget(await makeTestProviderScope(tester, child: const ChessdotstockApp()));
    await tester.pump();
    appNavigatorKey.currentState!.push(LanguageScreen.buildRoute());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Français'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(Localizations.localeOf(tester.element(find.byType(LanguageScreen))), const Locale('fr'));
    expect(Intl.defaultLocale, 'fr');

    await tester.scrollUntilVisible(
      find.text("Comme l'appareil"),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text("Comme l'appareil"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Comme l'appareil"));
    await tester.pumpAndSettle();
    expect(Localizations.localeOf(tester.element(find.byType(LanguageScreen))), const Locale('en'));
    expect(Intl.defaultLocale, 'en_US');
  });

  test('dates and numbers are the ones of the country of the device', () {
    expect(intlLocaleFor(const Locale('en'), const [Locale('en', 'GB')]), 'en_GB');
    expect(intlLocaleFor(const Locale('fr'), const [Locale('en', 'GB')]), 'fr');
    expect(intlLocaleFor(const Locale('en'), const [Locale('en', 'ZZ')]), 'en');
    expect(intlLocaleFor(const Locale('pt'), const [Locale('pt', 'BR')]), 'pt');
    expect(intlLocaleFor(const Locale('pt', 'BR'), const [Locale('pt', 'PT')]), 'pt_BR');
  });
}
