import "package:clock/clock.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/dates.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("something due says when, or that it has passed", () {
    expect(
      [
        for (final days in [-3, -1, 0, 1, 5]) formatDueIn(days),
      ],
      ["po terminie", "po terminie", "dziś", "jutro", "za 5 dni"],
    );
  });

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

  group("a range of days says once what both ends share", () {
    String range(DateTime start, DateTime end) =>
        withClock(Clock.fixed(DateTime(2026, 12, 5, 12)), () => formatDayRange(start, end));

    test("in Polish", () {
      expect(range(DateTime(2026, 12, 20), DateTime(2026, 12, 28)), "20–28 grudnia");
      expect(range(DateTime(2027, 1, 2), DateTime(2027, 1, 6)), "2–6 stycznia 2027");
      expect(range(DateTime(2026, 11, 30), DateTime(2026, 12, 2)), "30 listopada – 2 grudnia");
      expect(range(DateTime(2027, 1, 30), DateTime(2027, 2, 2)), "30 stycznia – 2 lutego 2027");
      expect(range(DateTime(2026, 12, 30), DateTime(2027, 1, 2)), "30 grudnia – 2 stycznia 2027");
      expect(range(DateTime(2027, 1, 2), DateTime(2027, 1, 2)), "2 stycznia 2027");
    });

    test("in English", () async {
      await LocaleSettings.setLocale(AppLocale.en);
      addTearDown(() => LocaleSettings.setLocale(AppLocale.pl));
      expect(range(DateTime(2026, 12, 20), DateTime(2026, 12, 28)), "December 20–28");
      expect(range(DateTime(2027, 1, 2), DateTime(2027, 1, 6)), "January 2–6, 2027");
      expect(range(DateTime(2026, 12, 30), DateTime(2027, 1, 2)), "December 30 – January 2, 2027");
    });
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
