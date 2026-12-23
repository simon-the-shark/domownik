import "dart:convert";

import "package:archive/archive.dart";
import "package:domownik/features/settlement/utils/settlement_math.dart";
import "package:domownik/features/settlement/utils/settlement_xlsx.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/xlsx_formulas.dart";

void main() {
  test("the summary is formulas over the expense amount", () {
    final bytes = settlementXlsx(
      title: "Listopad",
      correctionA: 50,
      household: HouseholdState(userId: UuidValue.fromString("01900000-0000-7000-8000-000000000001")),
      expenses: [
        Expense(
          // A control character from a pasted text, which XML does not allow.
          title: "Bie\u0002dronka & syn",
          amount: 10000,
          currency: "PLN",
          category: ExpenseCategory.groceries,
          spentOn: DateTime.utc(2026, 11, 2),
          split: SplitKind.household,
          shareA: 6000,
          shareB: 4000,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    final book = ZipDecoder().decodeBytes(bytes);
    final summary = utf8.decode(book.findFile("xl/worksheets/sheet1.xml")!.content);
    final list = utf8.decode(book.findFile("xl/worksheets/sheet2.xml")!.content);
    expect(list, contains("Biedronka &amp; syn"));
    final splits = utf8.decode(book.findFile("xl/worksheets/sheet3.xml")!.content);
    expect(summary, contains("SUM('Podziały'!B2:B2)"));
    expect(summary, contains("'Korekty'!B1"));
    expect(summary, contains("B7/100"));
    expect(splits, contains("INT(('Wydatki'!D2-'Wydatki'!J2)*'Wydatki'!G2/10000)"));
    expect(utf8.decode(book.findFile("xl/workbook.xml")!.content), contains('fullCalcOnLoad="1"'));
  });

  test("the formulas give the app's settlement for every kind of split, to the grosz", () {
    final household = fixtureHouseholdState();
    final (a, b) = (household.memberBySlot(MemberSlot.a)!.id, household.memberBySlot(MemberSlot.b)!.id);
    Expense expense(int amount, SplitKind split, UuidValue? payer, Shares shares) => Expense(
      title: "x",
      amount: amount,
      currency: "PLN",
      category: ExpenseCategory.groceries,
      spentOn: DateTime.utc(2026, 11, 2),
      payerId: payer,
      split: split,
      shareA: shares.a,
      shareB: shares.b,
      createdAt: DateTime.utc(2026),
    );
    final expenses = [
      for (final payer in [a, b, null])
        for (final amount in [1, 3, 1001, 12347, 987653])
          for (final others in [0, amount ~/ 3, amount]) ...[
            for (final split in [SplitKind.household, SplitKind.custom, SplitKind.onlyA, SplitKind.onlyB])
              expense(
                amount,
                split,
                payer,
                splitAmount(amount: amount - others, split: split, ratioA: 6500, payer: household.slotOf(payer)),
              ),
            // Typed amounts and receipt lines.
            for (final split in [SplitKind.custom, SplitKind.items])
              expense(amount, split, payer, (a: (amount - others) ~/ 7, b: amount - others - (amount - others) ~/ 7)),
          ],
    ];
    final breakdown = MonthBreakdown.of(expenses, household.slotOf);
    final sheets = XlsxFormulas(
      settlementXlsx(title: "Listopad", correctionA: 50, household: household, expenses: expenses),
    );
    expect(
      (sheets.number("Podsumowanie", "B3"), sheets.number("Podsumowanie", "C3")),
      (breakdown.paidShared.a, breakdown.paidShared.b),
    );
    expect(
      (sheets.number("Podsumowanie", "B4"), sheets.number("Podsumowanie", "C4")),
      (breakdown.shareShared.a, breakdown.shareShared.b),
    );
    expect(
      (sheets.number("Podsumowanie", "B5"), sheets.number("Podsumowanie", "C5")),
      (breakdown.forOther.a, breakdown.forOther.b),
    );
    expect(sheets.number("Podsumowanie", "B7"), breakdown.balanceA + 50);
    expect(sheets.number("Podsumowanie", "B9"), breakdown.joint.amount);
    expect(breakdown.balanceA, balanceA(expenses, household.slotOf));
  });
}
