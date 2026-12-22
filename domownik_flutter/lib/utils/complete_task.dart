import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

import "next_due.dart";
import "store_changes.dart";

/// Marks [task] done by [doneBy]; a repeating one also gets its next occurrence.
Future<void> completeTask(
  DatabaseSession session,
  Transaction transaction,
  Task task, {
  required UuidValue? doneBy,
  required DateTime now,
}) async {
  await task.copyWith(doneAt: now, doneBy: doneBy).storeChanges(session, since: task, transaction: transaction);
  if (nextDue(task.dueOn, task.repeat) case final next?) {
    await Task.db.insertRow(
      session,
      task.copyWith(id: null, dueOn: next, doneAt: null, doneBy: null, createdAt: now),
      transaction: transaction,
    );
  }
}
