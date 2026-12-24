import "package:domownik/features/settlement/api/settlement_exporter.dart";
import "package:domownik/providers/month_balance_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/xlsx_formulas.dart";

void main() {
  /// November closed at 40 zł, then a receipt for 20 zł came; December has 4 zł of its own.
  Future<FakeHousehold> household() async {
    final fake = await FakeHousehold.create();
    for (final (month, amount) in [(11, 4000), (11, 2000), (12, 400)]) {
      await Expense.db.insertRow(
        fake.session,
        Expense(
          title: "Zakupy",
          amount: amount,
          currency: "PLN",
          category: ExpenseCategory.groceries,
          spentOn: DateTime.utc(2026, month, 5),
          payerId: fake.me.id,
          split: SplitKind.onlyB,
          shareA: 0,
          shareB: amount,
          createdAt: DateTime.utc(2026),
        ),
      );
    }
    await Settlement.db.insertRow(
      fake.session,
      Settlement(month: "2026-11", balanceA: 4000, ratioA: 6000, closedAt: DateTime.utc(2026, 12)),
    );
    return fake;
  }

  test("a closed month keeps its balance, the open one carries what changed after closing", () async {
    final container = (await household()).container();
    Future<MonthBalance> balance(String month) =>
        readAsync(container, monthBalanceProvider(month), container.read(monthBalanceProvider(month).future));

    final november = await balance("2026-11");
    expect((november.balanceA, november.settlement?.month), (4000, "2026-11"));
    final december = await balance("2026-12");
    expect((december.balanceA, december.correctionA, december.settlement), (2400, 2000, null));
  });

  test("the spreadsheet of a month changed after closing adds up to its frozen balance", () async {
    final container = (await household()).container()..listen(monthBalanceProvider("2026-11"), (_, _) {});
    final bytes = await container.read(settlementExporterProvider.notifier).rangeXlsx("2026-11", "2026-11");
    expect(XlsxFormulas(bytes).number("Podsumowanie", "B7"), closeTo(40, 0.001));
  });
}
