import "package:domownik/utils/trading_sundays.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("Easter", () {
    expect(easterSunday(2026), DateTime(2026, 4, 5));
    expect(easterSunday(2027), DateTime(2027, 3, 28));
  });

  test("trading Sundays of 2026", () {
    final trading = [
      for (var day = DateTime(2026, 1, 4); day.year == 2026; day = DateTime(day.year, day.month, day.day + 7))
        if (isTradingSunday(day)) day,
    ];
    expect(trading, [
      DateTime(2026, 1, 25),
      DateTime(2026, 3, 29),
      DateTime(2026, 4, 26),
      DateTime(2026, 6, 28),
      DateTime(2026, 8, 30),
      DateTime(2026, 12, 6),
      DateTime(2026, 12, 13),
      DateTime(2026, 12, 20),
    ]);
  });

  test("the next Friday before a closed Sunday skips trading weekends", () {
    // Friday 2026-12-04 comes before trading Sunday 6.12; so do 11.12 and 18.12. 27.12 is closed.
    final next = nextClosedSunday(DateTime(2026, 12, 2));
    expect(next.friday, DateTime(2026, 12, 25));
    expect(next.sunday, DateTime(2026, 12, 27));
    expect(nextClosedSunday(DateTime(2026, 11, 27)).sunday, DateTime(2026, 11, 29));
  });
}
