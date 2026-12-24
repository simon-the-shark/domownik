import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../../../providers/google_calendar_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/google_event_mapping.dart";
import "../../../utils/series_days.dart";
import "../../../utils/store_changes.dart";
import "../utils/event_rows.dart";

part "events_repository.g.dart";

/// Events of the household calendar ("Dom") and of each person, by start time.
@riverpod
class EventsRepository extends _$EventsRepository {
  @override
  Stream<IList<CalendarEvent>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* CalendarEvent.db.watch(session, orderBy: (t) => t.startsAt).map((rows) => rows.toIList());
  }

  /// Inserts a new event (no id) or stores what changed in an existing one since [before], the row it was made from.
  /// Google gets it a few seconds later.
  Future<CalendarEvent> save(CalendarEvent event, {CalendarEvent? before}) async {
    final now = clock.now().toUtc();
    final saved = await writeInHousehold(
      ref,
      (session, transaction) => event.id == null
          ? CalendarEvent.db.insertRow(
              session,
              event.copyWith(createdAt: now, updatedAt: now),
              transaction: transaction,
            )
          : _change(event, before: before, session: session, transaction: transaction),
    );
    _schedule();
    return saved;
  }

  /// Stores [event]; the changed and skipped days of a series go along when it moves to another day, hour or person,
  /// and go away when it doesn't repeat anymore.
  Future<CalendarEvent> _change(
    CalendarEvent event, {
    required CalendarEvent? before,
    required DatabaseSession session,
    required Transaction transaction,
  }) async {
    final stored = await CalendarEvent.db.findById(session, event.id!, transaction: transaction);
    final saved = await event
        .copyWith(updatedAt: editedAt(stored?.googleSyncedAt))
        .storeChanges(session, since: before, transaction: transaction);
    if (stored == null || stored.recurrence == null || stored.recurringEventId != null) return saved;
    final days = await seriesDays(session, stored, transaction: transaction);
    if (saved.recurrence == null) {
      await _deleteRows(days, session: session, transaction: transaction);
      return saved;
    }
    for (final day in days) {
      final moved = followSeries(day, before: stored, after: saved);
      if (moved.sameValuesAs(day)) continue;
      await moved
          .copyWith(updatedAt: editedAt(day.googleSyncedAt))
          .storeChanges(session, since: day, transaction: transaction);
    }
    return saved;
  }

  Future<void> _deleteRows(
    List<CalendarEvent> rows, {
    required DatabaseSession session,
    required Transaction transaction,
  }) => CalendarEvent.db.deleteWhere(
    session,
    where: (t) => t.id.inSet({for (final row in rows) row.id!}),
    transaction: transaction,
  );

  /// Deletes an event; a series takes its changed and cancelled days with it. Returns those, for [restore].
  Future<List<CalendarEvent>> delete(CalendarEvent event) async {
    final days = await writeInHousehold(ref, (session, transaction) async {
      final days = event.recurrence == null
          ? const <CalendarEvent>[]
          : await seriesDays(session, event, transaction: transaction);
      await _deleteRows(days, session: session, transaction: transaction);
      await CalendarEvent.db.deleteRow(session, event, transaction: transaction);
      return days;
    });
    _schedule();
    return days;
  }

  /// Leaves out one day of a series ([occurrence] as unfolded by `expandEvents`, or a day changed before); returns the
  /// row that says so.
  Future<CalendarEvent> skipOccurrence(CalendarEvent occurrence) async {
    if (occurrence.recurringEventId == null) {
      return save(
        CalendarEvent(
          title: occurrence.title,
          startsAt: occurrence.startsAt,
          allDay: occurrence.allDay,
          memberId: occurrence.memberId,
          googleCalendarId: occurrence.googleCalendarId,
          recurringEventId: _seriesId(occurrence),
          originalStartsAt: occurrence.originalStartsAt,
          cancelled: true,
          createdAt: clock.now().toUtc(),
        ),
      );
    }
    final skipped = await writeInHousehold(
      ref,
      (session, transaction) => occurrence.changeStored(
        session,
        (row) => row.copyWith(cancelled: true, updatedAt: editedAt(row.googleSyncedAt)),
        transaction: transaction,
      ),
    );
    _schedule();
    return skipped ?? occurrence;
  }

  /// Takes back [skipOccurrence]. A day that was as planned needs no row again, unless Google knows it is off: then the
  /// row stays as an ordinary changed day, so Google gets the event back.
  Future<void> undoSkip(CalendarEvent skipped, CalendarEvent occurrence) async {
    await writeInHousehold(ref, (session, transaction) async {
      final row = await CalendarEvent.db.findById(session, skipped.id!, transaction: transaction);
      if (row == null) return;
      if (row.googleSyncedAt == null && occurrence.recurringEventId == null) {
        await CalendarEvent.db.deleteRow(session, row, transaction: transaction);
        return;
      }
      await row
          .copyWith(
            cancelled: false,
            title: occurrence.title,
            startsAt: occurrence.startsAt,
            allDay: occurrence.allDay,
            endsAt: occurrence.endsAt,
            place: occurrence.place,
            notes: occurrence.notes,
            updatedAt: editedAt(row.googleSyncedAt),
          )
          .storeChanges(session, since: row, transaction: transaction);
    });
    _schedule();
  }

  /// Takes back [delete]: the event as a new one (Google may have deleted the old one already) and, for a series, its
  /// changed and cancelled [days].
  Future<void> restore(CalendarEvent event, {List<CalendarEvent> days = const []}) async {
    final now = clock.now().toUtc();
    CalendarEvent anew(CalendarEvent row) =>
        row.copyWith(id: null, googleSyncedAt: null, updatedAt: now)..googleEventId = null;
    await writeInHousehold(ref, (session, transaction) async {
      final restored = await CalendarEvent.db.insertRow(session, anew(event), transaction: transaction);
      if (days.isEmpty) return;
      await CalendarEvent.db.insert(session, [
        for (final day in days) anew(day).copyWith(recurringEventId: _seriesId(restored)),
      ], transaction: transaction);
    });
    _schedule();
  }

  /// Hides the note about a change Google overwrote.
  Future<void> dismissConflict(CalendarEvent event) => writeInHousehold(
    ref,
    (session, transaction) =>
        event.changeStored(session, (stored) => stored.copyWith()..conflictNote = null, transaction: transaction),
  );

  void _schedule() => ref.read(googleCalendarProvider.notifier).schedule();
}

/// What the changed days of the series [event] (or of the series it is a day of) point to.
String _seriesId(CalendarEvent event) => event.googleEventId ?? googleIdOf(event.id!);
