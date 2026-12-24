import "package:clock/clock.dart";

import "../i18n/strings.g.dart";

// Dates without a time (all-day events, due dates) are stored as UTC midnight of the local calendar day, so they
// read back as the same day on every device. Times (event start) are stored as real UTC instants.

/// The local calendar day of [date], at midnight.
DateTime dateOnly(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// How a calendar day is stored.
DateTime storeDay(DateTime day) => DateTime.utc(day.year, day.month, day.day);

/// A stored day back to a local date.
DateTime readDay(DateTime stored) => DateTime(stored.year, stored.month, stored.day);

DateTime today() => dateOnly(clock.now());

/// Monday of the week [day] is in.
DateTime startOfWeek(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Whole days from today to [day]; negative in the past.
int daysFromToday(DateTime day) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).difference(DateTime.utc(today().year, today().month, today().day)).inDays;

/// ISO 8601 week number.
int isoWeek(DateTime day) {
  final thursday = DateTime(day.year, day.month, day.day + DateTime.thursday - day.weekday);
  final firstThursday = DateTime(thursday.year, 1, 4);
  return 1 + thursday.difference(startOfWeek(firstThursday)).inDays ~/ DateTime.daysPerWeek;
}

/// "5 grudnia", or "5 grudnia 2027" outside the current year.
String formatDay(DateTime day) {
  final d = t.common.dates;
  final month = d.monthsOf[day.month - 1];
  return day.year == today().year
      ? d.dayMonth(day: day.day, month: month)
      : d.dayMonthYear(day: day.day, month: month, year: day.year);
}

/// "2–6 stycznia", "30 stycznia – 2 lutego 2027", "30 grudnia – 2 stycznia 2027": what both days share is said once,
/// the current year not at all.
String formatDayRange(DateTime start, DateTime end) {
  if (isSameDay(start, end)) return formatDay(start);
  final d = t.common.dates;
  if (start.year != end.year) return d.range(from: formatDay(start), to: formatDay(end));
  final month = d.monthsOf[end.month - 1];
  final thisYear = end.year == today().year;
  if (start.month != end.month) {
    final from = d.dayMonth(day: start.day, month: d.monthsOf[start.month - 1]);
    return d.range(from: from, to: formatDay(end));
  }
  return thisYear
      ? d.daysMonth(from: start.day, to: end.day, month: month)
      : d.daysMonthYear(from: start.day, to: end.day, month: month, year: end.year);
}

/// "dziś", "jutro", "wczoraj", or [formatDay].
String formatRelativeDay(DateTime day) => switch (daysFromToday(day)) {
  0 => t.common.dates.today,
  1 => t.common.dates.tomorrow,
  -1 => t.common.dates.yesterday,
  _ => formatDay(day),
};

/// "dziś", "jutro", "za 5 dni" for something due in [days], or "po terminie" once that has passed.
String formatDueIn(int days) => days < 0 ? t.common.overdue : t.common.inDays(n: days);

/// "grudzień 2026".
String formatMonthYear(DateTime day) =>
    t.common.dates.monthYear(month: t.common.dates.months[day.month - 1], year: day.year);

/// "grudnia 2026", after a preposition ("Od grudnia 2026").
String formatMonthYearOf(DateTime day) =>
    t.common.dates.monthYear(month: t.common.dates.monthsOf[day.month - 1], year: day.year);

/// "18:30" in local time.
String formatTime(DateTime time) {
  final local = time.toLocal();
  return "${local.hour}:${local.minute.toString().padLeft(2, "0")}";
}

/// "18:30" / "8.05" / "7" → (hour, minute), or null.
({int hour, int minute})? parseTime(String text) {
  final match = RegExp(r"^\s*(\d{1,2})(?:[:.](\d{2}))?\s*$").firstMatch(text);
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2) ?? "0");
  if (hour > 23 || minute > 59) return null;
  return (hour: hour, minute: minute);
}

/// [day] moved by [days] calendar days (local date, safe across DST changes).
DateTime addDays(DateTime day, int days) => DateTime(day.year, day.month, day.day + days);

/// The first day of [day]'s month.
DateTime startOfMonth(DateTime day) => DateTime(day.year, day.month);

/// [day] moved by [months] months, clamped to the last day of a shorter month (31 January + 1 → 28 February).
DateTime addMonths(DateTime day, int months) {
  final first = DateTime(day.year, day.month + months);
  final length = daysInMonth(first);
  return DateTime(first.year, first.month, day.day > length ? length : day.day);
}

/// How many days [day]'s month has.
int daysInMonth(DateTime day) => DateTime(day.year, day.month + 1, 0).day;
