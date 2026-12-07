import "dates.dart";

/// Polish trading Sundays (ustawa o ograniczeniu handlu w niedziele, as amended for 2025): the last Sunday of
/// January, April, June and August, Palm Sunday, and the three Sundays before Christmas Eve. On every other Sunday
/// most shops are closed.
bool isTradingSunday(DateTime day) {
  if (day.weekday != DateTime.sunday) return false;
  final date = DateTime(day.year, day.month, day.day);
  final easter = easterSunday(day.year);
  if (date == DateTime(easter.year, easter.month, easter.day - 7)) return true;
  if (const [DateTime.january, DateTime.april, DateTime.june, DateTime.august].contains(day.month) &&
      addDays(date, DateTime.daysPerWeek).month != day.month) {
    return true;
  }
  if (day.month == DateTime.december) {
    final christmasEve = DateTime(day.year, DateTime.december, 24);
    final daysBefore = christmasEve.difference(date).inDays;
    return daysBefore > 0 && daysBefore <= 3 * DateTime.daysPerWeek;
  }
  return false;
}

/// Easter Sunday (Gregorian calendar, the anonymous "Meeus/Jones/Butcher" algorithm).
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final dayOfMonth = (h + l - 7 * m + 114) % 31 + 1;
  return DateTime(year, month, dayOfMonth);
}

/// The next Friday on or after [day] whose Sunday is closed, with that Sunday.
({DateTime friday, DateTime sunday}) nextClosedSunday(DateTime day) {
  var friday = DateTime(day.year, day.month, day.day + (DateTime.friday - day.weekday) % DateTime.daysPerWeek);
  while (true) {
    final sunday = DateTime(friday.year, friday.month, friday.day + 2);
    if (!isTradingSunday(sunday)) return (friday: friday, sunday: sunday);
    friday = DateTime(friday.year, friday.month, friday.day + DateTime.daysPerWeek);
  }
}
