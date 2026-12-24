import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../config/report_config.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/month_balance_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/month_key.dart";
import "../../../utils/personal_expense.dart";
import "../models/month_report.dart";
import "../utils/report_math.dart";

part "month_report_provider.g.dart";

/// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet, the household, and the
/// month's settlement, deadlines and cooking (closing the month on the settlement screen shows here at once).
@riverpod
Stream<MonthReport> monthReport(Ref ref, String month) async* {
  // All watched before the first wait: a rebuild in between would leave the rest without a valid ref.
  final householdFuture = ref.watch(householdStateProvider.future);
  final expensesFuture = ref.watch(monthExpensesProvider(month).future);
  final previousFuture = ref.watch(monthExpensesProvider(shiftMonth(month, -1)).future);
  final balanceFuture = ref.watch(monthBalanceProvider(month).future);
  final medicinesFuture = ref.watch(medicinesProvider.future);
  final sessionFuture = ref.watch(syncSessionProvider.future);
  final household = await householdFuture;
  // The report is in złoty: expenses kept in a foreign currency are left out.
  final expenses = zlotyExpenses(await expensesFuture).toIList();
  final previous = zlotyExpenses(await previousFuture).toIList();
  final balance = await balanceFuture;
  final medicines = await medicinesFuture;
  final session = await sessionFuture;

  final start = storeDay(monthStart(month));
  final end = storeDay(monthStart(shiftMonth(month, 1)));
  yield* CookLog.db
      .watch(
        session,
        where: (t) => (t.cookedOn >= start) & (t.cookedOn < end),
        alsoTriggerOnTables: [Deadline.t, Recipe.t],
      )
      .asyncMap(
        (cooked) => _report(
          session,
          month: month,
          start: start,
          end: end,
          cooked: cooked,
          balance: balance,
          household: household,
          expenses: expenses,
          previous: previous,
          medicines: medicines,
        ),
      );
}

Future<MonthReport> _report(
  OfflineSyncDatabaseSession session, {
  required String month,
  required DateTime start,
  required DateTime end,
  required List<CookLog> cooked,
  required MonthBalance balance,
  required HouseholdState household,
  required IList<Expense> expenses,
  required IList<Expense> previous,
  required IList<Medicine> medicines,
}) async {
  // A moment, not a day: the month begins at midnight here, not in UTC.
  final from = monthStart(month).toUtc();
  final until = monthStart(shiftMonth(month, 1)).toUtc();
  final done = await Deadline.db.count(session, where: (t) => (t.doneAt >= from) & (t.doneAt < until));
  final counts = <UuidValue, int>{};
  for (final log in cooked) {
    counts.update(log.recipeId, (n) => n + 1, ifAbsent: () => 1);
  }
  final top = counts.entries.fold<MapEntry<UuidValue, int>?>(
    null,
    (best, entry) => best == null || entry.value > best.value ? entry : best,
  );
  final recipe = top == null ? null : await Recipe.db.findById(session, top.key);

  final limit = addDays(readDay(end), ReportConfig.expiringWithinDays);
  final expiring = medicines
      .where((medicine) => medicine.expiresOn != null)
      .where((medicine) => !readDay(medicine.expiresOn!).isBefore(readDay(start)))
      .where((medicine) => readDay(medicine.expiresOn!).isBefore(limit))
      .length;

  final spending = spendingOf(
    expenses: expenses,
    previous: previous,
    slotOf: household.slotOf,
    isHidden: (expense) => isPartnerPersonal(expense, household),
  );
  return MonthReport(
    month: month,
    total: spending.total,
    previousTotal: previous.fold(0, (sum, expense) => sum + expense.ours),
    shared: spending.shared,
    joint: spending.joint,
    personalA: spending.personalA,
    personalB: spending.personalB,
    categories: spending.categories,
    stores: spending.stores,
    balanceA: balance.balanceA,
    settlement: balance.settlement,
    doneDeadlines: done,
    expiringMedicines: expiring,
    topRecipe: recipe == null || top == null ? null : (name: recipe.title, times: top.value),
  );
}
