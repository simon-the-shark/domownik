import "package:domownik/features/expenses/api/store_history_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

void main() {
  test("someone else's personal shopping is not learned from", () async {
    final fake = await FakeHousehold.create();
    for (final (store, split) in [("Jubiler", SplitKind.onlyB), ("Lidl", SplitKind.household)]) {
      await Expense.db.insertRow(
        fake.session,
        Expense(
          title: store,
          store: store,
          amount: 1000,
          currency: "PLN",
          category: ExpenseCategory.gifts,
          spentOn: DateTime.utc(2026, 12, 3),
          payerId: fake.partner.id,
          split: split,
          shareA: split == SplitKind.onlyB ? 0 : 600,
          shareB: split == SplitKind.onlyB ? 1000 : 400,
          createdAt: DateTime.utc(2026),
        ),
      );
    }
    final container = fake.container();
    final history = await readAsync(container, storeHistoryProvider, container.read(storeHistoryProvider.future));
    expect(history.map((expense) => expense.store), ["Lidl"]);
  });
}
