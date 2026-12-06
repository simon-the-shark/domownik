import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "expense_by_id_provider.g.dart";

/// One expense for the editor; null once it is gone (deleted on the other phone).
@riverpod
Future<Expense?> expenseById(Ref ref, UuidValue id) async {
  final session = await ref.watch(syncSessionProvider.future);
  return Expense.db.findById(session, id);
}
