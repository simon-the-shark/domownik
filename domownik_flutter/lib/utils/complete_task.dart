import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

import "next_due.dart";
import "store_changes.dart";

/// Marks [task] done by [doneBy]; a repeating one also gets its next occurrence. One that is done already stays as it
/// is: a double tap must not leave two next occurrences.
Future<void> completeTask(
  DatabaseSession session,
  Transaction transaction,
  Task task, {
  required UuidValue? doneBy,
  required DateTime now,
}) async {
  final stored = await Task.db.findById(session, task.id!, transaction: transaction);
  if (stored == null || stored.doneAt != null) return;
  await stored.copyWith(doneAt: now, doneBy: doneBy).storeChanges(session, since: stored, transaction: transaction);
  final previous = await _previousDue(session, transaction, stored);
  if (nextDue(stored.dueOn, stored.repeat, previousDue: previous) case final next?) {
    await Task.db.insertRow(
      session,
      stored.copyWith(id: null, dueOn: next, doneAt: null, doneBy: null, createdAt: now),
      transaction: transaction,
    );
  }
}

/// Takes back [completeTask]: [task] is open again and its next occurrence goes away, unless it was changed (another
/// day, list or note) or done meanwhile. The two aren't linked: the next one was created at the moment this one was done.
Future<void> reopenTask(DatabaseSession session, Transaction transaction, Task task) async {
  final stored = await Task.db.findById(session, task.id!, transaction: transaction);
  final doneAt = stored?.doneAt;
  if (stored == null || doneAt == null) return;
  if (stored.repeat != TaskRepeat.none) {
    final previous = await _previousDue(session, transaction, stored);
    final next = nextDue(stored.dueOn, stored.repeat, previousDue: previous);
    await Task.db.deleteWhere(
      session,
      where: (t) =>
          t.createdAt.equals(doneAt) &
          t.title.equals(stored.title) &
          t.repeat.equals(stored.repeat) &
          t.ownerId.equals(stored.ownerId) &
          t.dueOn.equals(next) &
          t.notes.equals(stored.notes) &
          t.doneAt.equals(null),
      transaction: transaction,
    );
  }
  await stored.copyWith(doneAt: null, doneBy: null).storeChanges(session, since: stored, transaction: transaction);
}

/// The due day of the occurrence of a monthly [task] before this one. Occurrences aren't linked: it is the same task by
/// title, due in the month before, on the same list or done at the moment this one was created (it may have moved to
/// another list since).
Future<DateTime?> _previousDue(DatabaseSession session, Transaction transaction, Task task) async {
  final due = task.dueOn;
  if (due == null || task.repeat != TaskRepeat.monthly) return null;
  final month = DateTime.utc(due.year, due.month);
  final before = DateTime.utc(due.year, due.month - 1);
  final row = await Task.db.findFirstRow(
    session,
    where: (t) =>
        t.title.equals(task.title) &
        (t.ownerId.equals(task.ownerId) | t.doneAt.equals(task.createdAt)) &
        t.repeat.equals(task.repeat) &
        t.doneAt.notEquals(null) &
        (t.dueOn >= before) &
        (t.dueOn < month),
    transaction: transaction,
  );
  return row?.dueOn;
}
