import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../utils/deadline_rules.dart";

part "deadlines_repository.g.dart";

/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
/// called from notification buttons, with no screen listening.
@Riverpod(keepAlive: true)
class DeadlinesRepository extends _$DeadlinesRepository {
  @override
  void build() {}

  /// Inserts a new deadline (no id) or updates an existing one.
  Future<Deadline> save(Deadline deadline) => writeInHousehold(
    ref,
    (session, transaction) => deadline.id == null
        ? Deadline.db.insertRow(session, deadline.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : Deadline.db.updateRow(session, deadline, transaction: transaction),
  );

  /// Marks it dealt with; a repeating one gets its next occurrence, which is returned.
  Future<Deadline?> markDone(Deadline deadline) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    await Deadline.db.updateRow(session, deadline.copyWith(doneAt: now), transaction: transaction);
    final next = nextDeadline(deadline.dueOn, deadline.repeat);
    if (next == null) return null;
    return Deadline.db.insertRow(
      session,
      deadline.copyWith(id: null, dueOn: next, doneAt: null, createdAt: now),
      transaction: transaction,
    );
  });

  /// Takes back [markDone]: reopens it and removes the next occurrence it created.
  Future<void> undoDone(Deadline deadline, Deadline? next) => writeInHousehold(ref, (session, transaction) async {
    await Deadline.db.updateRow(session, deadline.copyWith(doneAt: null), transaction: transaction);
    if (next != null) await Deadline.db.deleteRow(session, next, transaction: transaction);
  });

  Future<void> delete(Deadline deadline) async {
    final id = deadline.id;
    if (id != null) await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    await writeInHousehold(
      ref,
      (session, transaction) => Deadline.db.deleteRow(session, deadline, transaction: transaction),
    );
  }

  Future<void> restore(Deadline deadline) => writeInHousehold(
    ref,
    (session, transaction) => Deadline.db.insertRow(session, deadline.copyWith(id: null), transaction: transaction),
  );

  /// Marks the deadline with [id] dealt with (from a notification); null when it is gone or already done.
  Future<Deadline?> markDoneById(UuidValue id) async {
    final session = await ref.read(syncSessionProvider.future);
    final deadline = await Deadline.db.findById(session, id);
    if (deadline == null || deadline.doneAt != null) return null;
    await markDone(deadline);
    return deadline;
  }

  /// Sets the days before deadlines of [type] to remind (empty: none).
  Future<void> setReminderDays(DeadlineType type, List<int> days) => writeInHousehold(ref, (
    session,
    transaction,
  ) async {
    final value = ({...days}.toList()..sort((a, b) => b.compareTo(a))).join(",");
    final existing = await DeadlineReminder.db.find(
      session,
      where: (t) => t.type.equals(type),
      transaction: transaction,
    );
    if (existing.isEmpty) {
      await DeadlineReminder.db.insertRow(
        session,
        DeadlineReminder(type: type, daysBefore: value),
        transaction: transaction,
      );
      return;
    }
    await DeadlineReminder.db.updateRow(session, existing.first.copyWith(daysBefore: value), transaction: transaction);
    if (existing.length > 1) {
      await DeadlineReminder.db.delete(session, existing.sublist(1), transaction: transaction);
    }
  });
}
