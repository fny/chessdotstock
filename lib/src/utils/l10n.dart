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
