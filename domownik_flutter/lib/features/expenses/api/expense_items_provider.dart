import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "expense_items_provider.g.dart";

/// The receipt lines of one expense (split per line), in receipt order.
@riverpod
Future<List<ExpenseItem>> expenseItems(Ref ref, UuidValue expenseId) async {
  final session = await ref.watch(syncSessionProvider.future);
  return ExpenseItem.db.find(session, where: (t) => t.expenseId.equals(expenseId), orderBy: (t) => t.position);
}
