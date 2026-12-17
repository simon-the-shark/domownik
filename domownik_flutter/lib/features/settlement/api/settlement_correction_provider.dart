import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/month_key.dart";
import "../utils/settlement_correction.dart";

part "settlement_correction_provider.g.dart";

/// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).
@riverpod
Stream<int> settlementCorrection(Ref ref, String month) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final household = await ref.watch(householdStateProvider.future);
  final before = storeDay(monthStart(month));
  yield* Settlement.db.watch(session, alsoTriggerOnTables: [Expense.t]).asyncMap((settlements) async {
    final previous = shiftMonth(month, -1);
    if (!settlements.any((settlement) => settlement.month == previous)) return 0;
    final expenses = await Expense.db.find(session, where: (t) => t.spentOn < before);
    return pendingCorrection(
      month: month,
      settlements: settlements,
      earlierExpenses: zlotyExpenses(expenses),
      slotOf: household.slotOf,
    );
  });
}
