import "package:clock/clock.dart";
import "package:domownik/features/settlement/utils/settlement_csv.dart";
import "package:domownik/features/settlement/utils/settlement_math.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("CSV for Polish Excel: BOM, semicolons, decimal commas, quoted cells and the balance", () {
    withClock(Clock.fixed(DateTime(2026, 12, 20)), () {
      final household = fixtureHouseholdState();
      final szymon = household.memberBySlot(MemberSlot.a)!.id;
      final expenses = [
        Expense(
          title: "Zakupy; weekend",
          store: "Biedronka",
          amount: 8647,
          currency: "PLN",
          category: ExpenseCategory.groceries,
          spentOn: DateTime.utc(2026, 12, 5),
          payerId: szymon,
          split: SplitKind.household,
          shareA: 5189,
          shareB: 3458,
          createdAt: DateTime.utc(2026, 12, 5),
        ),
      ];
      final breakdown = MonthBreakdown.of(expenses, household.slotOf);
      final csv = settlementCsv(
        monthName: "grudzień 2026",
        expenses: expenses,
        breakdown: breakdown,
        correctionA: 0,
        balanceA: breakdown.balanceA,
        household: household,
      );
      final lines = csv.split("\r\n");
      expect(csv.startsWith("﻿"), isTrue);
      expect(lines[2], "Data;Co;Sklep;Kategoria;Kto zapłacił;Podział;Kwota;Udział: Szymon;Udział: Ola");
      expect(lines[3], '5 grudnia;"Zakupy; weekend";Biedronka;Spożywcze;Szymon;wspólne;86,47;51,89;34,58');
      expect(lines.where((line) => line.startsWith("Saldo;")).single, "Saldo;34,58;-34,58");
    });
  });
}
