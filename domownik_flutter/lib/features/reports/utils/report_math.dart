import "package:domownik_client/domownik_client.dart";

import "../../../config/report_config.dart";
import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";
import "../models/month_report.dart";

/// The expense part of the report: totals, the shared / personal / joint split, categories against last month and
/// the top stores. What was paid for someone else is not counted.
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
}) {
  var total = 0;
  var shared = 0;
  var joint = 0;
  var personalA = 0;
  var personalB = 0;
  final byCategory = <ExpenseCategory, int>{};
  final byStore = <String, ({int amount, int count})>{};
  for (final expense in expenses) {
    // Paid only for someone else.
    if (expense.ours == 0) continue;
    total += expense.ours;
    byCategory.update(expense.category, (sum) => sum + expense.ours, ifAbsent: () => expense.ours);
    final store = expense.store?.trim();
    if (store != null && store.isNotEmpty) {
      final current = byStore[store] ?? (amount: 0, count: 0);
      byStore[store] = (amount: current.amount + expense.ours, count: current.count + 1);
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
  final stores = [
    for (final MapEntry(key: store, value: spend) in byStore.entries)
      (store: store, amount: spend.amount, count: spend.count),
  ]..sort((x, y) => y.amount.compareTo(x.amount));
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
