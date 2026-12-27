import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';

Locale getSystemLocale(WidgetsBinding widgetsBinding) {
  return AppLocalizations.delegate.isSupported(widgetsBinding.platformDispatcher.locale)
      ? widgetsBinding.platformDispatcher.locale
      : const Locale('en');
}

/// Setup [Intl.defaultLocale] and timeago locale and messages.
Locale setupIntl(WidgetsBinding widgetsBinding) {
  final locale = getSystemLocale(widgetsBinding);

  Intl.defaultLocale = locale.toLanguageTag();

  return locale;
}
