import "package:domownik/models/person_slot.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik/utils/money.dart";
import "package:domownik/utils/month_key.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("parses and formats amounts in grosze", () {
    expect(parseMoney("86,47"), 8647);
    expect(parseMoney("86.4"), 8640);
    expect(parseMoney("1 234,56 zł"), 123456);
    expect(parseMoney("12"), 1200);
    expect(parseMoney("12,345"), isNull);
    expect(parseMoney("abc"), isNull);
    expect(formatMoneyInput(123456), "1234,56");
    expect(formatMoney(8647), "86,47 zł");
  });

  test("splits to the grosz, the rounding grosz goes to the payer", () {
    expect(splitAmount(amount: 1001, split: SplitKind.household, ratioA: 5000, payer: PersonSlot.b), (a: 500, b: 501));
    expect(splitAmount(amount: 1001, split: SplitKind.household, ratioA: 5000, payer: PersonSlot.a), (a: 501, b: 500));
    expect(splitAmount(amount: 10000, split: SplitKind.custom, ratioA: 7000), (a: 7000, b: 3000));
    expect(splitAmount(amount: 999, split: SplitKind.onlyB, ratioA: 5000), (a: 0, b: 999));
  });

  test("months", () {
    expect(monthKey(DateTime(2026, 3, 9)), "2026-03");
    expect(shiftMonth("2026-12", 1), "2027-01");
    expect(shiftMonth("2026-01", -1), "2025-12");
    expect(parseMonthKey("2026-13"), isNull);
    expect(parseMonthKey("2026-11"), "2026-11");
  });

  test("a receipt split per line: listed lines on their own, the rest by the ratio", () {
    // 120 zł at 60/40, a 30 zł cream only for B and a 10 zł line shared: 80 + 10 shared, 30 for B.
    final shares = splitLines(
      amount: 12000,
      lines: [(amount: 3000, split: SplitKind.onlyB), (amount: 1000, split: SplitKind.household)],
      ratioA: 6000,
      payer: PersonSlot.a,
    );
    expect(shares, (a: 5400, b: 6600));
    final odd = splitLines(amount: 1001, lines: [(amount: 1, split: SplitKind.onlyA)], ratioA: 6000);
    expect(odd.a + odd.b, 1001);
  });

  test("a receipt line for someone else is nobody's share", () {
    // 120 zł at 60/40 with 20 zł for a friend: 100 zł shared.
    final shares = splitLines(
      amount: 12000,
      lines: [(amount: 2000, split: othersLine)],
      ratioA: 6000,
      payer: PersonSlot.a,
    );
    expect(shares, (a: 6000, b: 4000));
    expect(splitLine(amount: 2000, split: othersLine, ratioA: 6000), (a: 0, b: 0));
  });
}
