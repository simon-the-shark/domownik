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
  final previous = await _previousDue(session, transaction, task);
  if (nextDue(task.dueOn, task.repeat, previousDue: previous) case final next?) {
    await Task.db.insertRow(
      session,
      task.copyWith(id: null, dueOn: next, doneAt: null, doneBy: null, createdAt: now),
      transaction: transaction,
    );
  }
}

/// The due day of the occurrence of a monthly [task] before this one. Occurrences aren't linked: it is the same task by
/// title and list, due in the month before.
Future<DateTime?> _previousDue(DatabaseSession session, Transaction transaction, Task task) async {
  final due = task.dueOn;
  if (due == null || task.repeat != TaskRepeat.monthly) return null;
  final month = DateTime.utc(due.year, due.month);
  final before = DateTime.utc(due.year, due.month - 1);
  final row = await Task.db.findFirstRow(
    session,
    where: (t) =>
        t.title.equals(task.title) &
        t.ownerId.equals(task.ownerId) &
        t.repeat.equals(task.repeat) &
        t.doneAt.notEquals(null) &
        (t.dueOn >= before) &
        (t.dueOn < month),
    transaction: transaction,
  );
  return row?.dueOn;
}
