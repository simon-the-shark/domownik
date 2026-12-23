import "package:clock/clock.dart";
import "package:domownik/utils/dates.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("weeks start on Monday and have ISO numbers", () {
    expect(startOfWeek(DateTime(2026, 12, 5)), DateTime(2026, 11, 30));
    expect(isoWeek(DateTime(2026, 12, 5)), 49);
    expect(isoWeek(DateTime(2027)), 53);
    expect(isoWeek(DateTime(2026)), 1);
  });

  test("relative days and times", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 12)), () {
      expect(formatRelativeDay(DateTime(2026, 12, 5)), "dziś");
      expect(formatRelativeDay(DateTime(2026, 12, 6)), "jutro");
      expect(formatDay(DateTime(2026, 12, 24)), "24 grudnia");
      expect(formatDay(DateTime(2027, 1, 2)), "2 stycznia 2027");
      expect(formatMonthYear(DateTime(2026, 12)), "grudzień 2026");
      expect(formatMonthYearOf(DateTime(2026, 12)), "grudnia 2026");
      expect(daysFromToday(DateTime(2026, 12)), -4);
    });
    expect(formatTime(DateTime(2026, 12, 5, 8, 5)), "8:05");
  });

  test("parses times", () {
    expect(parseTime("18:30"), (hour: 18, minute: 30));
    expect(parseTime("7"), (hour: 7, minute: 0));
    expect(parseTime("8.05"), (hour: 8, minute: 5));
    expect(parseTime("25:00"), isNull);
    expect(parseTime("abc"), isNull);
  });

  test("stored days round-trip", () {
    final day = DateTime(2026, 12, 24);
    expect(readDay(storeDay(day)), day);
    expect(storeDay(day).isUtc, isTrue);
  });

  test("months: first day, and moving by months clamps to a shorter month", () {
    expect(startOfMonth(DateTime(2026, 12, 24)), DateTime(2026, 12));
    expect(addMonths(DateTime(2027, 1, 31), 1), DateTime(2027, 2, 28));
    expect(addMonths(DateTime(2026, 12, 15), 1), DateTime(2027, 1, 15));
    expect(addMonths(DateTime(2027, 1, 15), -1), DateTime(2026, 12, 15));
  });
}
