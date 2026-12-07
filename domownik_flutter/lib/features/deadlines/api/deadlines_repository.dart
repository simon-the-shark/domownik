import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/attachments_provider.dart";
import "../../../providers/google_calendar_provider.dart";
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

  /// Inserts a new deadline (no id) or updates an existing one; it goes to the "Dom" calendar in Google too.
  Future<Deadline> save(Deadline deadline) async {
    final now = clock.now().toUtc();
    final saved = await writeInHousehold(
      ref,
      (session, transaction) => deadline.id == null
          ? Deadline.db.insertRow(
              session,
              deadline.copyWith(createdAt: now, updatedAt: now),
              transaction: transaction,
            )
          : Deadline.db.updateRow(session, deadline.copyWith(updatedAt: now), transaction: transaction),
    );
    _schedule();
    return saved;
  }

  /// A deadline deleted in Google is kept until confirmed here: [keep] puts it back into Google.
  Future<void> resolveDeletedInGoogle(Deadline deadline, {required bool keep}) async {
    if (!keep) {
      await delete(deadline);
      return;
    }
    await writeInHousehold(
      ref,
      (session, transaction) => Deadline.db.updateRow(
        session,
        deadline.copyWith(updatedAt: clock.now().toUtc())..deletedInGoogleAt = null,
        transaction: transaction,
      ),
    );
    _schedule();
  }

  void _schedule() => ref.read(googleCalendarProvider.notifier).schedule();

  /// Marks it dealt with; a repeating one gets its next occurrence, which is returned.
  Future<Deadline?> markDone(Deadline deadline) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    await Deadline.db.updateRow(
      session,
      deadline.copyWith(doneAt: now, updatedAt: now),
      transaction: transaction,
    );
    final next = nextDeadline(deadline.dueOn, deadline.repeat);
    if (next == null) return null;
    _schedule();
    return Deadline.db.insertRow(
      session,
      deadline.copyWith(id: null, dueOn: next, doneAt: null, createdAt: now, updatedAt: now, googleSyncedAt: null)
        ..googleEventId = null,
      transaction: transaction,
    );
  });

  /// Takes back [markDone]: reopens it and removes the next occurrence it created.
  Future<void> undoDone(Deadline deadline, Deadline? next) => writeInHousehold(ref, (session, transaction) async {
    await Deadline.db.updateRow(
      session,
      deadline.copyWith(doneAt: null, updatedAt: clock.now().toUtc()),
      transaction: transaction,
    );
    if (next != null) await Deadline.db.deleteRow(session, next, transaction: transaction);
  });

  /// Deletes the deadline and its files; returns the files for [restore].
  Future<List<Attachment>> delete(Deadline deadline) async {
    final id = deadline.id;
    final files = id == null ? const <Attachment>[] : await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    await writeInHousehold(
      ref,
      (session, transaction) => Deadline.db.deleteRow(session, deadline, transaction: transaction),
    );
    _schedule();
    return files;
  }

  /// Puts a deleted deadline back under a new id (its Google event is gone) with its [files].
  Future<void> restore(Deadline deadline, [List<Attachment> files = const []]) async {
    final restored = await writeInHousehold(
      ref,
      (session, transaction) => Deadline.db.insertRow(
        session,
        deadline.copyWith(id: null, googleSyncedAt: null, updatedAt: clock.now().toUtc())..googleEventId = null,
        transaction: transaction,
      ),
    );
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(files, ownerId: restored.id);
    _schedule();
  }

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
