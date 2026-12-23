import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show ColumnOrderingOperations;

import "../../../config/expenses_config.dart";
import "../../../providers/sync_session_provider.dart";

part "store_history_provider.g.dart";

/// Recent expenses that name a store, newest first: the editor learns the usual category and split from them.
@riverpod
Future<IList<Expense>> storeHistory(Ref ref) async {
  final session = await ref.watch(syncSessionProvider.future);
  final rows = await Expense.db.find(
    session,
    where: (t) => t.store.notEquals(null),
    orderByList: (t) => [t.spentOn.desc()],
    limit: ExpensesConfig.hintHistory,
  );
  return rows.toIList();
}
