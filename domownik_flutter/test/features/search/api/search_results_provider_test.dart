import "package:domownik/features/search/api/search_results_provider.dart";
import "package:domownik/features/search/models/search_hit.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

void main() {
  test("finds recipes by ingredient, medicines by substance, expenses by store; titles first", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container()..listen(householdStateProvider, (_, _) {});
    final created = DateTime.utc(2026);
    final soup = await Recipe.db.insertRow(
      fake.session,
      Recipe(title: "Zupa dyniowa", servings: 4, tags: "", favorite: false, createdAt: created, updatedAt: created),
    );
    await Ingredient.db.insertRow(fake.session, Ingredient(recipeId: soup.id!, name: "Imbir", position: 0));
    await Recipe.db.insertRow(
      fake.session,
      Recipe(title: "Imbirowa herbata", servings: 1, tags: "", favorite: false, createdAt: created, updatedAt: created),
    );
    await Medicine.db.insertRow(
      fake.session,
      Medicine(name: "Apap", kind: MedicineKind.medicine, substance: "Paracetamol", createdAt: created),
    );
    await Expense.db.insertRow(
      fake.session,
      Expense(
        title: "Zakupy",
        store: "Biedronka Imbirowa",
        amount: 1250,
        currency: "PLN",
        category: ExpenseCategory.groceries,
        spentOn: DateTime.utc(2026, 12, 3),
        split: SplitKind.household,
        shareA: 625,
        shareB: 625,
        createdAt: created,
      ),
    );

    final hits = await container.read(searchResultsProvider("imbir").future);
    expect(hits.map((hit) => (hit.kind, hit.title, hit.extra)), [
      (SearchKind.recipe, "Imbirowa herbata", null),
      (SearchKind.recipe, "Zupa dyniowa", "Imbir"),
      (SearchKind.expense, "Zakupy", "Biedronka Imbirowa"),
    ]);
    expect((await container.read(searchResultsProvider("paracetamol").future)).single.title, "Apap");
    expect(await container.read(searchResultsProvider("i").future), isEmpty);
  });

  test("someone else's personal expense is not found, mine is", () async {
    final fake = await FakeHousehold.create();
    for (final (payer, split) in [(fake.partner.id, SplitKind.onlyB), (fake.me.id, SplitKind.onlyA)]) {
      await Expense.db.insertRow(
        fake.session,
        Expense(
          title: "Prezent $split",
          store: "Jubiler",
          amount: 90000,
          currency: "PLN",
          category: ExpenseCategory.gifts,
          spentOn: DateTime.utc(2026, 12, 3),
          payerId: payer,
          split: split,
          shareA: split == SplitKind.onlyA ? 90000 : 0,
          shareB: split == SplitKind.onlyB ? 90000 : 0,
          createdAt: DateTime.utc(2026),
        ),
      );
    }
    final container = fake.container();
    final hits = await readAsync(
      container,
      searchResultsProvider("jubiler"),
      container.read(searchResultsProvider("jubiler").future),
    );
    expect(hits.single.title, "Prezent ${SplitKind.onlyA}");
  });
}
