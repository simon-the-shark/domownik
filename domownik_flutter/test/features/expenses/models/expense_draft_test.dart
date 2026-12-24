import "package:domownik/features/expenses/models/expense_draft.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  final household = fixtureHouseholdState();
  final history = [
    Expense(
      title: "Rossmann",
      store: "Rossmann",
      amount: 100,
      currency: "PLN",
      category: ExpenseCategory.cosmetics,
      spentOn: DateTime.utc(2026, 11),
      split: SplitKind.onlyB,
      shareA: 0,
      shareB: 100,
      createdAt: DateTime.utc(2026, 11),
    ),
  ].lock;
  final schemes = [
    SplitScheme(
      name: "Drogeria",
      store: "rossmann",
      split: SplitKind.custom,
      customRatioA: 2000,
      createdAt: DateTime.utc(2026),
    ),
  ].lock;

  test("a new expense is paid by the signed-in person", () {
    final draft = ExpenseDraft.fresh(household: household);
    expect((draft.payerId, draft.customRatioA, draft.currency), (household.me!.id, 6000, "PLN"));
  });

  test("the store's usual category and split; a saved scheme wins", () {
    final draft = ExpenseDraft.fresh(household: household);
    final usual = draft.withStoreHint("rossmann ", schemes: const IListConst([]), history: history);
    expect((usual.category, usual.split, usual.suggested), (ExpenseCategory.cosmetics, SplitKind.onlyB, true));

    final scheme = draft.withStoreHint("Rossmann", schemes: schemes, history: history);
    expect((scheme.scheme, scheme.split, scheme.customRatioA), ("Drogeria", SplitKind.custom, 2000));
    // Another store: the scheme's name goes away.
    expect(scheme.withStoreHint("Lidl", schemes: schemes, history: history).scheme, isNull);
  });

  test("the receipt rules of a store's scheme don't follow to another store", () {
    final rules = [schemes.single.copyWith(itemRules: "szampon\tonlyB")].lock;
    final scheme = ExpenseDraft.fresh(household: household)
        .withStoreHint("Rossmann", schemes: rules, history: const IListConst([]));
    expect((scheme.lineRules, scheme.suggested), ("szampon\tonlyB", true));

    final other = scheme.withStoreHint("Lidl", schemes: rules, history: history);
    expect((other.lineRules, other.suggested), (null, false));
    final usual = scheme.withStoreHint("Rossmann", schemes: const IListConst([]), history: history);
    expect((usual.lineRules, usual.suggested), (null, true));
  });

  test("a store not seen before takes back what the store typed before it suggested", () {
    final usual = ExpenseDraft.fresh(household: household)
        .withStoreHint("Rossmann", schemes: const IListConst([]), history: history);
    final other = usual.withStoreHint("Kwiaciarnia", schemes: const IListConst([]), history: history);
    expect((other.category, other.split, other.suggested), (ExpenseCategory.groceries, SplitKind.household, false));
    final picked = usual
        .copyWith(splitTouched: true)
        .withStoreHint("Kwiaciarnia", schemes: const IListConst([]), history: history);
    expect(picked.split, SplitKind.onlyB);
  });

  test("what was picked by hand stays", () {
    final draft = ExpenseDraft.fresh(household: household);
    final split = draft.copyWith(splitTouched: true).withStoreHint("Rossmann", schemes: schemes, history: history);
    expect((split.split, split.customRatioA, split.scheme), (SplitKind.household, 6000, "Drogeria"));
    final category = draft.copyWith(categoryTouched: true);
    expect(category.withStoreHint("Rossmann", schemes: schemes, history: history), category);
  });
}
