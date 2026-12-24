import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/expense_currency.dart";
import "../utils/expense_split.dart";
import "household_provider.dart";
import "month_expenses_provider.dart";
import "month_settlement_provider.dart";
import "settlement_correction_provider.dart";

part "month_balance_provider.g.dart";

/// What A and B owe each other for a month, in grosze (positive: B owes A). `balanceA` includes `correctionA`, the late
/// changes of earlier closed months. `settlement` is there once the month is closed.
typedef MonthBalance = ({int balanceA, int correctionA, Settlement? settlement});

/// The balance of [month] ("2026-12"), the same on every screen and widget: frozen for a closed month, else its
/// expenses so far with the correction it carries.
@riverpod
Future<MonthBalance> monthBalance(Ref ref, String month) async {
  // All watched before the first wait: a rebuild in between would leave the rest without a valid ref.
  final householdFuture = ref.watch(householdStateProvider.future);
  final expensesFuture = ref.watch(monthExpensesProvider(month).future);
  final settlementFuture = ref.watch(monthSettlementProvider(month).future);
  final correctionFuture = ref.watch(settlementCorrectionProvider(month).future);
  final household = await householdFuture;
  final expenses = await expensesFuture;
  final settlement = await settlementFuture;
  final correction = await correctionFuture;
  if (settlement != null) {
    return (balanceA: settlement.balanceA, correctionA: settlement.correctionA ?? 0, settlement: settlement);
  }
  final own = balanceA(zlotyExpenses(expenses), household.slotOf);
  return (balanceA: own + correction, correctionA: correction, settlement: null);
}
