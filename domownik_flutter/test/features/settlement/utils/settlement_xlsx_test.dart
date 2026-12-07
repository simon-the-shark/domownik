import "dart:convert";

import "package:archive/archive.dart";
import "package:domownik/features/settlement/utils/settlement_xlsx.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("the summary is formulas over the expense amount", () {
    final bytes = settlementXlsx(
      title: "Listopad",
      correctionA: 50,
      household: HouseholdState(userId: UuidValue.fromString("01900000-0000-7000-8000-000000000001")),
      expenses: [
        Expense(
          title: "Biedronka",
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
    final splits = utf8.decode(book.findFile("xl/worksheets/sheet3.xml")!.content);
    expect(summary, contains("SUM('Podziały'!B2:B2)"));
    expect(summary, contains("'Korekty'!B1"));
    expect(summary, contains("B7/100"));
    expect(splits, contains("INT('Wydatki'!D2*'Wydatki'!G2/10000)"));
    expect(utf8.decode(book.findFile("xl/workbook.xml")!.content), contains('fullCalcOnLoad="1"'));
  });
}
