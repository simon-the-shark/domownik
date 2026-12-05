import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show ColumnOrderingOperations;

import "../../../providers/sync_session_provider.dart";

part "store_history_provider.g.dart";

/// How many recent expenses the hints learn from.
const _historySize = 300;

/// Recent expenses that name a store, newest first: the editor learns the usual category and split from them.
@riverpod
Future<IList<Expense>> storeHistory(Ref ref) async {
  final session = await ref.watch(syncSessionProvider.future);
  final rows = await Expense.db.find(
    session,
    where: (t) => t.store.notEquals(null),
    orderByList: (t) => [t.spentOn.desc()],
    limit: _historySize,
  );
  return rows.toIList();
}
