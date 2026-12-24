import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../../../providers/attachments_provider.dart";
import "../../../providers/google_calendar_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/google_event_mapping.dart";
import "../../../utils/next_due.dart";
import "../../../utils/store_changes.dart";
import "../utils/deadline_rules.dart";

part "deadlines_repository.g.dart";

/// Writes to the deadline safe. Reading goes through the shared `activeDeadlinesProvider`. Kept alive: it is also
/// called from notification buttons, with no screen listening.
@Riverpod(keepAlive: true)
class DeadlinesRepository extends _$DeadlinesRepository {
  @override
  void build() {}

  /// Inserts a new deadline (no id) or stores what changed in an existing one since [before], the row it was made from;
  /// it goes to the "Dom" calendar in Google too.
  Future<Deadline> save(Deadline deadline, {Deadline? before}) async {
    final now = clock.now().toUtc();
    final saved = await writeInHousehold(
      ref,
      (session, transaction) => deadline.id == null
          ? Deadline.db.insertRow(
              session,
              deadline.copyWith(createdAt: now, updatedAt: now),
              transaction: transaction,
            )
          : _change(deadline, before: before, session: session, transaction: transaction),
    );
    _schedule();
    return saved;
  }

  Future<Deadline> _change(
    Deadline deadline, {
    required Deadline? before,
    required DatabaseSession session,
    required Transaction transaction,
  }) async {
    final stored = await Deadline.db.findById(session, deadline.id!, transaction: transaction);
    return deadline
        .copyWith(updatedAt: editedAt(stored?.googleSyncedAt))
        .storeChanges(session, since: before, transaction: transaction);
  }

  /// Adds a deadline from a template, unless one with its title is open already (a double tap, or the other phone was
  /// first).
  Future<void> addTemplate(Deadline deadline) async {
    final now = clock.now().toUtc();
    await writeInHousehold(ref, (session, transaction) async {
      final open = await Deadline.db.findFirstRow(
        session,
        where: (t) => t.title.equals(deadline.title) & t.doneAt.equals(null),
        transaction: transaction,
      );
      if (open != null) return;
      await Deadline.db.insertRow(
        session,
        deadline.copyWith(createdAt: now, updatedAt: now),
        transaction: transaction,
      );
    });
    _schedule();
  }

  /// A deadline deleted in Google is kept until confirmed here: [keep] puts it back into Google.
  Future<void> resolveDeletedInGoogle(Deadline deadline, {required bool keep}) async {
    if (!keep) {
      await delete(deadline);
      return;
    }
    await writeInHousehold(
      ref,
      (session, transaction) => deadline.changeStored(
        session,
        (stored) => stored.copyWith(updatedAt: editedAt(stored.googleSyncedAt))..deletedInGoogleAt = null,
        transaction: transaction,
      ),
    );
    _schedule();
  }

  void _schedule() => ref.read(googleCalendarProvider.notifier).schedule();

  /// Marks it dealt with; a repeating one gets its next occurrence, which is returned. Nothing happens when it is done
  /// already (a double tap, or the other phone was first).
  Future<Deadline?> markDone(Deadline deadline) async {
    final next = await writeInHousehold(ref, (session, transaction) async {
      final now = clock.now().toUtc();
      final stored = await Deadline.db.findById(session, deadline.id!, transaction: transaction);
      if (stored == null || stored.doneAt != null) return null;
      await stored
          .copyWith(doneAt: now, updatedAt: editedAt(stored.googleSyncedAt))
          .storeChanges(session, since: stored, transaction: transaction);
      final dueOn = await _nextDueOn(session, transaction, stored);
      if (dueOn == null) return null;
      final nextId = nextRowId(stored.id!);
      // Kept when this one was reopened, because it was changed or dealt with by then.
      if (await Deadline.db.findById(session, nextId, transaction: transaction) != null) return null;
      return Deadline.db.insertRow(
        session,
        stored.copyWith(
          id: nextId,
          dueOn: dueOn,
          doneAt: null,
          createdAt: now,
          updatedAt: now,
          googleSyncedAt: null,
          deletedInGoogleAt: null,
        )..googleEventId = null,
        transaction: transaction,
      );
    });
    _schedule();
    return next;
  }

  Future<DateTime?> _nextDueOn(DatabaseSession session, Transaction transaction, Deadline deadline) async =>
      nextDeadline(
        deadline.dueOn,
        deadline.repeat,
        startedOnLeapDay: await _startedOnLeapDay(session, transaction, deadline),
      );

  /// Whether [deadline], due on 28 February, came from one due on 29 February. Occurrences aren't linked: it is the
  /// same deadline by title, done, on the last leap day before.
  Future<bool> _startedOnLeapDay(DatabaseSession session, Transaction transaction, Deadline deadline) async {
    final leapDay = leapDayBefore(deadline.dueOn);
    if (leapDay == null) return false;
    final row = await Deadline.db.findFirstRow(
      session,
      where: (t) => t.title.equals(deadline.title) & t.dueOn.equals(leapDay) & t.doneAt.notEquals(null),
      transaction: transaction,
    );
    return row != null;
  }

  /// Takes back [markDone], right away or later: reopens it and removes the next occurrence it created, unless that one
  /// was changed, dealt with or got files meanwhile.
  Future<void> undoDone(Deadline deadline) async {
    await writeInHousehold(ref, (session, transaction) async {
      final stored = await Deadline.db.findById(session, deadline.id!, transaction: transaction);
      if (stored == null || stored.doneAt == null) return;
      await (stored.copyWith(
        updatedAt: editedAt(stored.googleSyncedAt),
      )..doneAt = null).storeChanges(session, since: stored, transaction: transaction);
      // One made by an earlier version has an id of its own: it was created at the moment this one was done.
      final next =
          await Deadline.db.findById(session, nextRowId(stored.id!), transaction: transaction) ??
          await Deadline.db.findFirstRow(
            session,
            where: (t) => t.createdAt.equals(stored.doneAt) & t.title.equals(stored.title) & t.id.notEquals(stored.id),
            transaction: transaction,
          );
      if (next == null || next.doneAt != null) return;
      if (next.dueOn != await _nextDueOn(session, transaction, stored)) return;
      if (!next.sameValuesAs(stored, except: _ownColumns)) return;
      final files = await Attachment.db.count(
        session,
        where: (t) => t.ownerId.equals(next.id),
        transaction: transaction,
      );
      if (files == 0) await Deadline.db.deleteRow(session, next, transaction: transaction);
    });
    _schedule();
  }

  /// What each occurrence of a repeating deadline has of its own.
  static const _ownColumns = {
    "dueOn",
    "doneAt",
    "createdAt",
    "updatedAt",
    "googleEventId",
    "googleSyncedAt",
    "deletedInGoogleAt",
  };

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
    final deadline = await openById(id);
    if (deadline != null) await markDone(deadline);
    return deadline;
  }

  /// The deadline with [id], null when it is gone or already done.
  Future<Deadline?> openById(UuidValue id) async {
    final session = await ref.read(syncSessionProvider.future);
    final deadline = await Deadline.db.findById(session, id);
    return deadline?.doneAt == null ? deadline : null;
  }
}
