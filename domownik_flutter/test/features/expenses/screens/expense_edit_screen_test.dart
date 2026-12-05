import "package:clock/clock.dart";
import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik/features/expenses/api/split_schemes_provider.dart";
import "package:domownik/features/expenses/api/store_history_provider.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/category_ratios_provider.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeWriter extends ExpensesWriter {
  _FakeWriter(this.saved);

  final List<Expense> saved;

  @override
  Future<Expense> save(Expense expense) async {
    saved.add(expense);
    return expense;
  }
}

void main() {
  testWidgets("a new expense gets the store's usual category and an exact split", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    var done = 0;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Rossmann", onDone: () => done++),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith(
            (ref) => Future.syncValue(
              [
                Expense(
                  title: "Rossmann",
                  store: "Rossmann",
                  amount: 100,
                  currency: "PLN",
                  category: ExpenseCategory.cosmetics,
                  spentOn: DateTime.utc(2026, 11),
                  split: SplitKind.household,
                  shareA: 50,
                  shareB: 50,
                  createdAt: DateTime.utc(2026, 11),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      await tester.enterText(find.byType(EditableText).first, "10,01");
      await tester.pump();
      spotText(t.expenses.edit.suggested).existsOnce();
      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      expect(done, 1);
      final expense = saved.single;
      expect(expense.title, "Rossmann");
      expect(expense.category, ExpenseCategory.cosmetics);
      expect(expense.amount, 1001);
      expect(expense.shareA + expense.shareB, 1001);
      expect(expense.spentOn, DateTime.utc(2026, 12, 5));
    });
  });

  testWidgets("a saved scheme for the store fills the split; a category exception sets the shared ratio", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Rossmann", onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value({ExpenseCategory.cosmetics: 5000}.lock)),
          splitSchemesProvider.overrideWith(
            (ref) => Stream.value(
              [
                SplitScheme(
                  name: "Kosmetyki osobno",
                  store: "rossmann",
                  split: SplitKind.onlyB,
                  category: ExpenseCategory.cosmetics,
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spotText(t.expenses.ratios.schemeApplied(name: "Kosmetyki osobno")).existsOnce();
      spotText(t.expenses.edit.splitShared(ratio: "50/50")).existsOnce();
      await tester.enterText(find.byType(EditableText).first, "20");
      await tester.pump();
      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      final expense = saved.single;
      expect(expense.split, SplitKind.onlyB);
      expect(expense.category, ExpenseCategory.cosmetics);
      expect((expense.shareA, expense.shareB), (0, 2000));
    });
  });
}
