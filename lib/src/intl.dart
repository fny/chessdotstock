import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';

/// The locale of the dates and numbers of an app shown in [appLocale].
///
/// The translations are per language, but dates and numbers also depend on the country: it is the
/// one of the device ([systemLocales]) if it is in the same language, so that English is written
/// with British dates on a British phone.
String intlLocaleFor(Locale appLocale, List<Locale> systemLocales) {
  for (final Locale(:languageCode, :countryCode) in systemLocales) {
    if (countryCode == null || languageCode != appLocale.languageCode) continue;
    final locale = Locale(languageCode, countryCode);
    // Another translation of the same language, such as Brazilian Portuguese.
    if (locale != appLocale && AppLocalizations.supportedLocales.contains(locale)) continue;
    if (appLocale.countryCode != null && locale != appLocale) continue;
    if (DateFormat.localeExists(locale.toString())) return locale.toString();
  }
  return appLocale.toString();
}
