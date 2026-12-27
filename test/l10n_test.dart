import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/chessdotstock_app.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/chesscom/app_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/board_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/precompute_settings_screen.dart';
import 'package:lichess_mobile/src/view/chesscom/welcome_screen.dart';
import 'package:lichess_mobile/src/view/settings/engine_settings_screen.dart';
import 'package:lichess_mobile/src/view/settings/theme_settings_screen.dart';

import 'test_provider_scope.dart';

/// The languages in which the app has no text left in English.
const _kCompleteLanguages = [
  'ar', 'bg', 'bn', 'cs', 'da', 'de', 'el', 'es', 'fa', 'fi', 'fr', 'he', 'hi', 'hu', 'id', 'it', //
  'ja', 'ko', 'nb', 'nl', 'pl', 'pt', 'pt_BR', 'ro', 'ru', 'sr', 'sv', 'tr', 'uk', 'vi', 'zh', //
  'zh_TW',
];

Map<String, dynamic> _strings(String language) => {
  ...jsonDecode(io.File('lib/l10n/app_$language.arb').readAsStringSync()) as Map<String, dynamic>,
}..removeWhere((key, _) => key.startsWith('@'));

Set<String> _placeholders(Object? text) => {
  for (final match in RegExp(r'\{(\w+)[},]').allMatches('$text')) match[1]!,
};

Locale _locale(String language) {
  final parts = language.split('_');
  return Locale(parts.first, parts.length > 1 ? parts.last : null);
}

void main() {
  final english = _strings('en');

  test('the complete languages have every string', () {
    for (final language in _kCompleteLanguages) {
      expect(
        english.keys.toSet().difference(_strings(language).keys.toSet()),
        isEmpty,
        reason: language,
      );
    }
  });

  test('the strings have the same placeholders in every language', () {
    for (final file in io.Directory('lib/l10n').listSync()) {
      final language = RegExp(r'app_(\w+)\.arb$').firstMatch(file.path)?[1];
      if (language == null) continue;
      for (final MapEntry(:key, :value) in _strings(language).entries) {
        expect(_placeholders(value), _placeholders(english[key]), reason: '$language $key');
      }
    }
  });

  test('the comments of an analysis are translated', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final fr = lookupAppLocalizations(const Locale('fr'));
    const comment = 'Inaccuracy. Nf6+ was best.';
    expect(analysisCommentLabel(en, comment), comment);
    expect(
      analysisCommentLabel(fr, comment),
      '\u2068Imprécision. Le meilleur coup était \u2068Nf6+\u2069.\u2069',
    );
    expect(
      analysisCommentLabel(fr, 'Checkmate is now unavoidable. O-O was best.'),
      "\u2068L'échec et mat est maintenant inévitable. Le meilleur coup était \u2068O-O\u2069.\u2069",
    );
    expect(analysisCommentLabel(fr, 'A comment.'), 'A comment.');
  });

  test('the engine of a stored analysis is translated', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final de = lookupAppLocalizations(const Locale('de'));
    for (final (engine, english, german) in [
      ('Stockfish 19, 1M nodes per position', null, 'Stockfish 19, 1M Knoten pro Stellung'),
      ('Stockfish 19, 0.25s per position', null, 'Stockfish 19, 0.25s pro Stellung'),
      ('Stockfish 19, depth 18', 'Stockfish 19, Depth 18', 'Stockfish 19, Tiefe: 18'),
      ('Lichess cloud', null, 'Lichess-Cloud'),
      ('lichess.org', null, 'lichess.org'),
    ]) {
      expect(analysisEngineLabel(en, engine), english ?? engine);
      expect(analysisEngineLabel(de, engine), german);
    }
  });

  testWidgets('the screens fit on a small phone in every complete language', (tester) async {
    tester.view
      ..physicalSize = const Size(750, 1334)
      ..devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(() => Intl.defaultLocale = null);
    await tester.pumpWidget(await makeTestProviderScope(tester, child: const ChessdotstockApp()));
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(WelcomeScreen)));
    await container
        .read(precomputePreferencesProvider.notifier)
        .setStrength(PrecomputeStrength.custom);

    for (final (name, route) in [
      ('welcome', null),
      ('settings', AppSettingsScreen.buildRoute()),
      ('level', PrecomputeSettingsScreen.buildRoute()),
      ('engine', EngineSettingsScreen.buildRoute()),
      ('board', AnalysisBoardSettingsScreen.buildRoute()),
      ('theme', ThemeSettingsScreen.buildRoute()),
    ]) {
      if (route != null) appNavigatorKey.currentState!.push(route);
      for (final language in _kCompleteLanguages) {
        await container.read(generalPreferencesProvider.notifier).setLocale(_locale(language));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: '$name $language');
        if (route != null) {
          await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: '$name $language, scrolled');
          await tester.drag(find.byType(Scrollable).last, const Offset(0, 1000));
          await tester.pump(const Duration(seconds: 1));
        }
      }
      if (route != null) {
        appNavigatorKey.currentState!.pop();
        await tester.pump(const Duration(seconds: 1));
      }
    }
  });
}
