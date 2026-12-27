import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

DateFormat get _dateFormatterWithYear => DateFormat.yMMMMd();
DateFormat get _dateFormatterWithYearShort => DateFormat.yMMMd();

/// Formats the time of day of [date] in the locale's format (e.g. '3:05 PM' or '15:05'), or always
/// in 24-hour format if the user set their device to it.
String formatTimeOfDay(BuildContext context, DateTime date) => MaterialLocalizations.of(context)
    .formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Formats a date as a relative date string from now.
String relativeDate(AppLocalizations l10n, DateTime date, {bool shortDate = true}) {
  final now = DateTime.now();
  final diff = date.difference(now);

  final yearFormatter = shortDate ? _dateFormatterWithYearShort : _dateFormatterWithYear;

  if (diff.isNegative) {
    if (diff.inDays == 0) {
      return diff.inHours == 0
          ? diff.inMinutes == 0
                ? l10n.timeagoRightNow
                : l10n.timeagoNbMinutesAgo(diff.inMinutes.abs())
          : l10n.timeagoNbHoursAgo(diff.inHours.abs());
    }
    // Past a day, count calendar days rather than 24 hour periods, so that a date matches the day
    // it falls on (e.g. 2 days ago at 22:00 is "2 days ago" at 08:00, not "Yesterday").
    final local = date.toLocal();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
    return days == 1
        ? l10n.yesterday
        : days <= 7
        ? l10n.timeagoNbDaysAgo(days)
        : days <= 30
        ? l10n.timeagoNbWeeksAgo((days / 7).round())
        : days <= 365
        ? l10n.timeagoNbMonthsAgo((days / 30).round())
        : yearFormatter.format(date);
  }
  return diff.inDays == 0
      ? diff.inHours == 0
            ? diff.inMinutes == 0
                  ? l10n.timeagoInNbSeconds(diff.inSeconds)
                  : l10n.timeagoInNbMinutes(diff.inMinutes)
            : l10n.timeagoInNbHours(diff.inHours)
      : diff.inDays.abs() <= 7
      ? l10n.timeagoInNbDays(diff.inDays)
      : diff.inDays.abs() <= 30
      ? l10n.timeagoInNbWeeks((diff.inDays.abs() / 7).round())
      : diff.inDays.abs() <= 365
      ? l10n.timeagoInNbMonths((diff.inDays.abs() / 30).round())
      : yearFormatter.format(date);
}

/// The name of a language of the app, in this language, as on the website of Lichess.
String localeName(Locale locale) => switch (locale) {
  Locale(languageCode: 'af') => 'Afrikaans',
  Locale(languageCode: 'ar') => 'العربية',
  Locale(languageCode: 'az') => 'Azərbaycanca',
  Locale(languageCode: 'be') => 'Беларуская',
  Locale(languageCode: 'bg') => 'български език',
  Locale(languageCode: 'bn') => 'বাংলা',
  Locale(languageCode: 'bs') => 'Bosanski',
  Locale(languageCode: 'ca') => 'Català, valencià',
  Locale(languageCode: 'cs') => 'Čeština',
  Locale(languageCode: 'da') => 'Dansk',
  Locale(languageCode: 'de') => 'Deutsch',
  Locale(languageCode: 'el') => 'Ελληνικά',
  Locale(languageCode: 'en') => 'English',
  Locale(languageCode: 'eo') => 'Esperanto',
  Locale(languageCode: 'es') => 'Español',
  Locale(languageCode: 'et') => 'Eesti keel',
  Locale(languageCode: 'eu') => 'Euskara',
  Locale(languageCode: 'fa') => 'فارسی',
  Locale(languageCode: 'fi') => 'Suomen kieli',
  Locale(languageCode: 'fr') => 'Français',
  Locale(languageCode: 'gl') => 'Galego',
  Locale(languageCode: 'gsw') => 'Schwizerdütsch',
  Locale(languageCode: 'he') => 'עִבְרִית',
  Locale(languageCode: 'hi') => 'हिन्दी, हिंदी',
  Locale(languageCode: 'hr') => 'Hrvatski',
  Locale(languageCode: 'hu') => 'Magyar',
  Locale(languageCode: 'hy') => 'Հայերեն',
  Locale(languageCode: 'id') => 'Bahasa Indonesia',
  Locale(languageCode: 'it') => 'Italiano',
  Locale(languageCode: 'ja') => '日本語',
  Locale(languageCode: 'kk') => 'қазақша',
  Locale(languageCode: 'ko') => '한국어',
  Locale(languageCode: 'lt') => 'Lietuvių kalba',
  Locale(languageCode: 'lv') => 'Latviešu valoda',
  Locale(languageCode: 'mk') => 'македонски јази',
  Locale(languageCode: 'nb') => 'Norsk bokmål',
  Locale(languageCode: 'nl') => 'Nederlands',
  Locale(languageCode: 'pl') => 'Polski',
  Locale(languageCode: 'pt', countryCode: 'BR') => 'Português (BR)',
  Locale(languageCode: 'pt') => 'Português',
  Locale(languageCode: 'ro') => 'Română',
  Locale(languageCode: 'ru') => 'русский язык',
  Locale(languageCode: 'sk') => 'Slovenčina',
  Locale(languageCode: 'sl') => 'Slovenščina',
  Locale(languageCode: 'sq') => 'Shqip',
  Locale(languageCode: 'sr') => 'Српски језик',
  Locale(languageCode: 'sv') => 'Svenska',
  Locale(languageCode: 'tr') => 'Türkçe',
  Locale(languageCode: 'uk') => 'українська',
  Locale(languageCode: 'uz') => 'Özbekça',
  Locale(languageCode: 'vi') => 'Tiếng Việt',
  Locale(languageCode: 'zh', countryCode: 'TW') => '繁體中文',
  Locale(languageCode: 'zh') => '简体中文',
  _ => locale.toString(),
};

final _analysisCommentRegExp = RegExp(
  r'^(Inaccuracy|Mistake|Blunder|Checkmate is now unavoidable|Lost forced checkmate sequence)\. '
  r'(\S+) was best\.$',
);

/// A comment of a computer analysis, which is always in English, in the language of [l10n]. Any
/// other comment is returned as it is.
String analysisCommentLabel(AppLocalizations l10n, String comment) {
  if (l10n.localeName == 'en') return comment;
  final match = _analysisCommentRegExp.firstMatch(comment);
  if (match == null) return comment;
  final judgment = switch (match[1]) {
    'Inaccuracy' => l10n.inaccuracy,
    'Mistake' => l10n.mistake,
    'Blunder' => l10n.blunder,
    'Checkmate is now unavoidable' => l10n.appMateUnavoidable,
    _ => l10n.appLostMate,
  };
  // The isolates put the words in the right order in a language written from right to left: the
  // comment is among moves written from left to right, and has one itself (`Nf6+`).
  return '\u2068$judgment. ${l10n.bestWasX('\u2068${match[2]}\u2069')}.\u2069';
}
