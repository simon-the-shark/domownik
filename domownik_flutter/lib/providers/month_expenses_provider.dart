import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/dates.dart";
import "../utils/month_key.dart";
import "sync_session_provider.dart";

part "month_expenses_provider.g.dart";

/// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.
@riverpod
Stream<IList<Expense>> monthExpenses(Ref ref, String month) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final start = storeDay(monthStart(month));
  final end = storeDay(monthStart(shiftMonth(month, 1)));
  yield* Expense.db
      .watch(session, where: (t) => (t.spentOn >= start) & (t.spentOn < end), orderBy: (t) => t.spentOn)
      .map((rows) => rows.reversed.toIList());
}
