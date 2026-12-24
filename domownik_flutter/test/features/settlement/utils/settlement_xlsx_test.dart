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
    expect(summary, contains("ROUND('Korekty'!B1*100,0)"));
    // Amounts are shown in złoty, with two decimals.
    expect(list, contains('<c r="F2" s="1"><v>100.0</v></c>'));
    expect(utf8.decode(book.findFile("xl/styles.xml")!.content), contains('numFmtId="4"'));
    expect(splits, contains("INT((ROUND('Wydatki'!F2*100,0)-ROUND('Wydatki'!N2*100,0))*'Wydatki'!K2/10000)"));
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
    int grosze(String cell) => (sheets.number("Podsumowanie", cell) * 100).round();
    expect((grosze("B3"), grosze("C3")), (breakdown.paidShared.a, breakdown.paidShared.b));
    expect((grosze("B4"), grosze("C4")), (breakdown.shareShared.a, breakdown.shareShared.b));
    expect((grosze("B5"), grosze("C5")), (breakdown.forOther.a, breakdown.forOther.b));
    expect(grosze("B7"), breakdown.balanceA + 50);
    expect(grosze("B8"), breakdown.joint.amount);
    expect(breakdown.balanceA, balanceA(expenses, household.slotOf));
  });

  test("an expense has its store, category and amount in a foreign currency; Ola's personal ones are one sum", () {
    final household = fixtureHouseholdState();
    final b = household.memberBySlot(MemberSlot.b)!.id;
    Expense expense(String title, int amount, SplitKind split, {String? store, int? euro}) => Expense(
      title: title,
      store: store,
      amount: amount,
      currency: euro == null ? "PLN" : "EUR",
      originalAmount: euro,
      category: ExpenseCategory.gifts,
      spentOn: DateTime.utc(2026, 11, 2),
      payerId: b,
      split: split,
      shareA: split == SplitKind.onlyB ? 0 : amount,
      shareB: split == SplitKind.onlyB ? amount : 0,
      createdAt: DateTime.utc(2026),
    );
    final bytes = settlementXlsx(
      title: "Listopad",
      correctionA: 0,
      household: household,
      expenses: [
        expense("Pierścionek", 90000, SplitKind.onlyB, store: "Jubiler"),
        expense("Prezent", 4251, SplitKind.onlyA, store: "Spar", euro: 1000),
        expense("Kolczyki", 10000, SplitKind.onlyB, store: "Jubiler"),
      ],
    );
    final list = utf8.decode(ZipDecoder().decodeBytes(bytes).findFile("xl/worksheets/sheet2.xml")!.content);
    for (final hidden in ["Pierścionek", "Kolczyki", "Jubiler"]) {
      expect(list, isNot(contains(hidden)));
    }
    for (final shown in ["Prezent", "Spar", "Prezenty", "EUR", "<v>10.0</v>", "Osobiste: Ola", "<v>1000.0</v>"]) {
      expect(list, contains(shown));
    }
    final sheets = XlsxFormulas(bytes);
    expect(sheets.number("Podsumowanie", "B7"), closeTo(-42.51, 0.001));
  });
}
