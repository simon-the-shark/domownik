import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../config/report_config.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/month_key.dart";
import "../models/month_report.dart";
import "../utils/report_math.dart";

part "month_report_provider.g.dart";

/// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.
@riverpod
Future<MonthReport> monthReport(Ref ref, String month) async {
  final household = await ref.watch(householdStateProvider.future);
  final expenses = await ref.watch(monthExpensesProvider(month).future);
  final previous = await ref.watch(monthExpensesProvider(shiftMonth(month, -1)).future);
  final medicines = await ref.watch(medicinesProvider.future);
  final session = await ref.watch(syncSessionProvider.future);

  final start = storeDay(monthStart(month));
  final end = storeDay(monthStart(shiftMonth(month, 1)));
  final settlement = await Settlement.db.findFirstRow(session, where: (t) => t.month.equals(month));
  final done = await Deadline.db.count(session, where: (t) => (t.doneAt >= start) & (t.doneAt < end));
  final cooked = await CookLog.db.find(session, where: (t) => (t.cookedOn >= start) & (t.cookedOn < end));
  final counts = <UuidValue, int>{};
  for (final log in cooked) {
    counts.update(log.recipeId, (n) => n + 1, ifAbsent: () => 1);
  }
  final top = counts.entries.fold<MapEntry<UuidValue, int>?>(
    null,
    (best, entry) => best == null || entry.value > best.value ? entry : best,
  );
  final recipe = top == null ? null : await Recipe.db.findById(session, top.key);

  final limit = readDay(end).add(const Duration(days: ReportConfig.expiringWithinDays));
  final expiring = medicines
      .where((medicine) => medicine.expiresOn != null)
      .where((medicine) => !readDay(medicine.expiresOn!).isBefore(readDay(start)))
      .where((medicine) => readDay(medicine.expiresOn!).isBefore(limit))
      .length;

  final spending = spendingOf(expenses: expenses, previous: previous, slotOf: household.slotOf);
  return MonthReport(
    month: month,
    total: spending.total,
    previousTotal: previous.fold(0, (sum, expense) => sum + expense.amount),
    shared: spending.shared,
    joint: spending.joint,
    personalA: spending.personalA,
    personalB: spending.personalB,
    categories: spending.categories,
    stores: spending.stores,
    balanceA: settlement?.balanceA ?? balanceA(expenses, household.slotOf),
    settlement: settlement,
    doneDeadlines: done,
    expiringMedicines: expiring,
    topRecipe: recipe == null || top == null ? null : (name: recipe.title, times: top.value),
  );
}
