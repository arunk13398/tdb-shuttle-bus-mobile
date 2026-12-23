import 'package:intl/intl.dart';

/// Utilities for converting between UTC and Indian Standard Time (IST, UTC+05:30).
///
/// All IST wall-clock values are returned with `isUtc == true` so Dart never
/// applies the host device timezone. Never calls `DateTime.toLocal()`.
const Duration istOffset = Duration(hours: 5, minutes: 30);

/// Converts a UTC [DateTime] into a [DateTime] whose fields represent IST
/// wall-clock date and time (`UTC+05:30`).
DateTime utcToIst(DateTime utc) {
  if (!utc.isUtc) {
    throw ArgumentError.value(utc, 'utc', 'Expected a UTC DateTime.');
  }
  final shifted = utc.add(istOffset);
  return DateTime.utc(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
    shifted.millisecond,
    shifted.microsecond,
  );
}

/// Converts an IST wall-clock [DateTime] into its corresponding UTC instant.
///
/// Only the calendar and clock fields (`year` through `microsecond`) of [ist]
/// are interpreted as IST; its timezone flag is ignored.
DateTime istToUtc(DateTime ist) {
  return DateTime.utc(
    ist.year,
    ist.month,
    ist.day,
    ist.hour,
    ist.minute,
    ist.second,
    ist.millisecond,
    ist.microsecond,
  ).subtract(istOffset);
}

/// Returns the IST calendar date (`year`, `month`, `day` only) for a UTC
/// instant.
DateTime istCalendarDate(DateTime utc) {
  final ist = utcToIst(utc);
  return DateTime.utc(ist.year, ist.month, ist.day);
}

/// Returns whether [a] and [b] share the same calendar `(year, month, day)`.
bool isSameCalendarDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Formats a calendar date as `YYYY-MM-DD`.
String formatIstDateKey(DateTime istDate) {
  final year = istDate.year.toString().padLeft(4, '0');
  final month = istDate.month.toString().padLeft(2, '0');
  final day = istDate.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

const List<String> _shortWeekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a UTC instant as an IST 12-hour clock label (e.g. `09:00 AM`).
String formatIstTime12Hour(DateTime utc) {
  final ist = utcToIst(utc);
  final period = ist.hour >= 12 ? 'PM' : 'AM';
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  final hourText = hour12.toString().padLeft(2, '0');
  final minuteText = ist.minute.toString().padLeft(2, '0');
  return '$hourText:$minuteText $period';
}

/// Formats an IST calendar date as a short readable label (e.g. `Wed, 23 Dec`).
String formatIstShortDate(DateTime istDate) {
  final weekday = _shortWeekdays[istDate.weekday - 1];
  final month = _shortMonths[istDate.month - 1];
  return '$weekday, ${istDate.day} $month';
}

/// Returns the short weekday label (e.g. `Wed`) for an IST calendar date.
String istWeekdayShort(DateTime istDate) => _shortWeekdays[istDate.weekday - 1];

/// Returns the short month label (e.g. `Dec`) for an IST calendar date.
String istMonthShort(DateTime istDate) => _shortMonths[istDate.month - 1];

/// Formats a UTC instant as a localized IST clock label using `intl`.
///
/// Always converts via [utcToIst] and never uses `DateTime.toLocal()`.
String formatIstTimeLocalized(DateTime utc, String locale) {
  final ist = utcToIst(utc);
  return DateFormat.jm(locale)
      .format(ist)
      .replaceAll('\u202F', ' ')
      .replaceAll('\u00A0', ' ');
}

/// Formats an IST calendar date as a localized short date (e.g. `Wed, 23 Dec`).
String formatIstShortDateLocalized(DateTime istDate, String locale) {
  return DateFormat('EEE, d MMM', locale).format(istDate);
}

/// Formats an IST calendar date's short weekday using [locale].
String formatIstWeekdayShortLocalized(DateTime istDate, String locale) {
  return DateFormat.E(locale).format(istDate);
}

/// Formats an IST calendar date's day and abbreviated month using [locale].
String formatIstDayMonthLocalized(DateTime istDate, String locale) {
  return DateFormat('d MMM', locale).format(istDate);
}
