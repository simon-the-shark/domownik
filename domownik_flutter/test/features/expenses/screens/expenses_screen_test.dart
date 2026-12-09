import "package:clock/clock.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/utils/money.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("lists the month with its balance and opens an expense", (tester) async {
    usePhoneSize(tester);
    final opened = <String>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpensesScreen(
          onOpenRatios: () {},
          onAdd: () {},
          onOpen: (id) => opened.add(id.uuid),
          onOpenCharges: () {},
          onOpenSettlement: opened.add,
          onCamera: () {},
        ),
        overrides: [
          ...widgetTestOverrides(),
          monthExpensesProvider("2026-12").overrideWith(
            (ref) => Stream.value(
              [
                Expense(
                  id: UuidValue.fromString("0190d3a0-0000-7000-8000-000000000001"),
                  title: "Biedronka",
                  store: "Biedronka",
                  amount: 10000,
                  currency: "PLN",
                  category: ExpenseCategory.groceries,
                  spentOn: DateTime.utc(2026, 12, 2),
                  split: SplitKind.household,
                  shareA: 5000,
                  shareB: 5000,
                  createdAt: DateTime.utc(2026, 12, 2),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spot<ExpensesScreen>().spotText(t.expenses.title).existsOnce();
      spotText("Biedronka").existsOnce();
      spotText(formatMoney(10000)).existsAtLeastOnce();
      await act.tap(spotText("Biedronka"));
      await act.tap(spotText(t.expenses.balance.title));
      expect(opened, ["0190d3a0-0000-7000-8000-000000000001", "2026-12"]);
    });
  });
}
