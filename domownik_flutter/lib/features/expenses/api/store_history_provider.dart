import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show ColumnOrderingOperations;

import "../../../config/expenses_config.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/personal_expense.dart";

part "store_history_provider.g.dart";

/// Recent expenses that name a store, newest first: the editor learns the usual category and split from them. Without
/// someone else's personal ones, of which only the month's sum is for everybody.
@riverpod
Future<IList<Expense>> storeHistory(Ref ref) async {
  final sessionFuture = ref.watch(syncSessionProvider.future);
  final householdFuture = ref.watch(householdStateProvider.future);
  final session = await sessionFuture;
  final household = await householdFuture;
  final rows = await Expense.db.find(
    session,
    where: (t) => t.store.notEquals(null),
    orderByList: (t) => [t.spentOn.desc()],
    limit: ExpensesConfig.hintHistory,
  );
  return rows.where((expense) => !isPartnerPersonal(expense, household)).toIList();
}
