import "package:domownik_client/domownik_client.dart";

import "../../../config/report_config.dart";
import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";
import "../models/month_report.dart";

/// The expense part of the report: totals, the shared / personal / joint split, categories against last month and
/// the top stores (whatever the case they were typed in). What was paid for someone else is not counted. The store of
/// an expense that [isHidden] (someone else's personal one) stays out: only its sum is for everybody.
({
  int total,
  int shared,
  int joint,
  int personalA,
  int personalB,
  List<CategorySpend> categories,
  List<StoreSpend> stores,
})
spendingOf({
  required Iterable<Expense> expenses,
  required Iterable<Expense> previous,
  required PersonSlot? Function(UuidValue? memberId) slotOf,
  required bool Function(Expense expense) isHidden,
}) {
  var total = 0;
  var shared = 0;
  var joint = 0;
  var personalA = 0;
  var personalB = 0;
  final byCategory = <ExpenseCategory, int>{};
  final byStore = <String, StoreSpend>{};
  for (final expense in expenses) {
    // Paid only for someone else.
    if (expense.ours == 0) continue;
    total += expense.ours;
    byCategory.update(expense.category, (sum) => sum + expense.ours, ifAbsent: () => expense.ours);
    final store = expense.store?.trim();
    if (store != null && store.isNotEmpty && !isHidden(expense)) {
      final key = store.toLowerCase();
      final current = byStore[key] ?? (store: store, amount: 0, count: 0);
      byStore[key] = (store: current.store, amount: current.amount + expense.ours, count: current.count + 1);
    }
    if (slotOf(expense.payerId) == null) {
      joint += expense.ours;
      continue;
    }
    switch (expense.split) {
      case SplitKind.onlyA:
        personalA += expense.ours;
      case SplitKind.onlyB:
        personalB += expense.ours;
      case SplitKind.household || SplitKind.custom || SplitKind.items:
        shared += expense.ours;
    }
  }
  final before = <ExpenseCategory, int>{};
  for (final expense in previous) {
    before.update(expense.category, (sum) => sum + expense.ours, ifAbsent: () => expense.ours);
  }
  final categories = [
    for (final category in {...byCategory.keys, ...before.keys})
      (category: category, amount: byCategory[category] ?? 0, previous: before[category] ?? 0),
  ]..sort((x, y) => y.amount.compareTo(x.amount));
  final stores = byStore.values.toList()..sort((x, y) => y.amount.compareTo(x.amount));
  return (
    total: total,
    shared: shared,
    joint: joint,
    personalA: personalA,
    personalB: personalB,
    categories: categories,
    stores: stores.take(ReportConfig.topCount).toList(),
  );
}
