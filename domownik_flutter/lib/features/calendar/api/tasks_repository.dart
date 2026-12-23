import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/complete_task.dart";
import "../../../utils/store_changes.dart";
import "../models/tasks_data.dart";

part "tasks_repository.g.dart";

/// The task lists (mine, each other person's, shared: owner null) and suggestions.
/// Changes to someone else's list are only suggestions, which the owner accepts or rejects. The own list of a person who
/// left the household is not shown (nobody could answer the suggestions); it is back when they are.
@riverpod
class TasksRepository extends _$TasksRepository {
  @override
  Stream<TasksData> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* Task.db
        .watch(session, orderBy: (t) => t.createdAt, alsoTriggerOnTables: [TaskSuggestion.t, Member.t])
        .asyncMap((tasks) async {
          final departed = await departedMemberIds(session);
          final suggestions = await TaskSuggestion.db.find(
            session,
            where: (t) => t.resolvedAt.equals(null),
            orderBy: (t) => t.createdAt,
          );
          return TasksData(
            tasks: tasks.where((task) => !departed.contains(task.ownerId)).toIList(),
            openSuggestions: suggestions.toIList(),
          );
        });
  }

  Future<void> add({
    required String title,
    required UuidValue? ownerId,
    DateTime? dueOn,
    TaskRepeat repeat = TaskRepeat.none,
    String? notes,
  }) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    await Task.db.insertRow(
      session,
      Task(
        title: title.trim(),
        notes: notes,
        ownerId: ownerId,
        dueOn: dueOn,
        repeat: repeat,
        createdBy: me,
        createdAt: clock.now().toUtc(),
      ),
      transaction: transaction,
    );
  });

  /// Edits a task on my list or the shared one; [before] is the row [task] was made from.
  Future<void> save(Task task, {required Task before}) => writeInHousehold(
    ref,
    (session, transaction) => task.storeChanges(session, since: before, transaction: transaction),
  );

  /// Checks a task off, or asks the owner to when it's on someone else's list. Returns true if it was a request.
  Future<bool> complete(Task task) => _ownOrSuggest(
    task,
    TaskSuggestionKind.complete,
    (session, transaction, me) => completeTask(session, transaction, task, doneBy: me, now: clock.now().toUtc()),
  );

  /// Opens a done task again; the next occurrence it left goes away while nobody touched it.
  Future<void> reopen(Task task) =>
      writeInHousehold(ref, (session, transaction) => reopenTask(session, transaction, task));

  /// Deletes, or asks the owner to. Returns true if it was a request.
  Future<bool> delete(Task task) => _ownOrSuggest(
    task,
    TaskSuggestionKind.delete,
    (session, transaction, _) => Task.db.deleteRow(session, task, transaction: transaction),
  );

  Future<void> restore(Task task) => writeInHousehold(
    ref,
    (session, transaction) => Task.db.insertRow(session, task.copyWith(id: null), transaction: transaction),
  );

  /// Moves a task to the shared list, or asks the owner to. Returns true if it was a request.
  Future<bool> moveToShared(Task task) => _ownOrSuggest(
    task,
    TaskSuggestionKind.moveToShared,
    (session, transaction, _) =>
        task.changeStored(session, (stored) => stored.copyWith(ownerId: null), transaction: transaction),
  );

  /// "Biorę to": a shared task goes to my list.
  Future<void> take(Task task) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    await task.changeStored(session, (stored) => stored.copyWith(ownerId: me), transaction: transaction);
  });

  /// The owner's answer to a suggestion; accepting applies it.
  Future<void> resolve(TaskSuggestion suggestion, {required bool accept}) =>
      writeInHousehold(ref, (session, transaction) async {
        final now = clock.now().toUtc();
        final task = await Task.db.findById(session, suggestion.taskId, transaction: transaction);
        if (accept && task != null) {
          switch (suggestion.kind) {
            case TaskSuggestionKind.complete:
              await completeTask(session, transaction, task, doneBy: suggestion.requestedBy, now: now);
            case TaskSuggestionKind.delete:
              await Task.db.deleteRow(session, task, transaction: transaction);
            case TaskSuggestionKind.moveToShared:
              await task.copyWith(ownerId: null).storeChanges(session, since: task, transaction: transaction);
          }
        }
        await suggestion
            .copyWith(resolvedAt: now, accepted: accept)
            .storeChanges(session, since: suggestion, transaction: transaction);
      });

  Future<bool> _ownOrSuggest(
    Task task,
    TaskSuggestionKind kind,
    Future<void> Function(OfflineSyncDatabaseSession session, Transaction transaction, UuidValue? me) own,
  ) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final owner = task.ownerId;
    if (owner == null || owner == me || me == null) {
      await own(session, transaction, me);
      await _closeRequests(session, transaction, task, done: kind);
      return false;
    }
    final open = await TaskSuggestion.db.findFirstRow(
      session,
      where: (t) => t.taskId.equals(task.id) & t.resolvedAt.equals(null) & t.kind.equals(kind),
      transaction: transaction,
    );
    if (open == null) {
      await TaskSuggestion.db.insertRow(
        session,
        TaskSuggestion(taskId: task.id!, kind: kind, requestedBy: me, createdAt: clock.now().toUtc()),
        transaction: transaction,
      );
    }
    return true;
  });

  /// The owner did [done] to [task] directly: requests about it that are still open are answered (the same request
  /// as accepted, others as declined), so they don't come back with the task after an undo or a reopen.
  Future<void> _closeRequests(
    OfflineSyncDatabaseSession session,
    Transaction transaction,
    Task task, {
    required TaskSuggestionKind done,
  }) async {
    final open = await TaskSuggestion.db.find(
      session,
      where: (t) => t.taskId.equals(task.id) & t.resolvedAt.equals(null),
      transaction: transaction,
    );
    if (open.isEmpty) return;
    final now = clock.now().toUtc();
    for (final request in open) {
      await request
          .copyWith(resolvedAt: now, accepted: request.kind == done)
          .storeChanges(session, since: request, transaction: transaction);
    }
  }
}
