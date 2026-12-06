import "package:domownik/features/search/api/search_results_provider.dart";
import "package:domownik/features/search/models/search_hit.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("finds recipes by ingredient, medicines by substance, expenses by store; titles first", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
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
}
