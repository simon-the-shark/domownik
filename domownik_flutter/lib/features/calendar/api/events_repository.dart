import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/google_calendar_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/google_event_mapping.dart";
import "../../../utils/store_changes.dart";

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
          : event.copyWith(updatedAt: now).storeChanges(session, since: before, transaction: transaction),
    );
    _schedule();
    return saved;
  }

  /// Deletes an event; a series takes its changed and cancelled days with it. Returns those, for [restore].
  Future<List<CalendarEvent>> delete(CalendarEvent event) async {
    final days = await writeInHousehold(ref, (session, transaction) async {
      final days = event.recurrence == null
          ? const <CalendarEvent>[]
          : await CalendarEvent.db.deleteWhere(
              session,
              where: (t) => t.recurringEventId.equals(_seriesId(event)),
              transaction: transaction,
            );
      await CalendarEvent.db.deleteRow(session, event, transaction: transaction);
      return days;
    });
    _schedule();
    return days;
  }

  /// Leaves out one day of a series ([occurrence] as unfolded by `expandEvents`); returns the row that says so.
  Future<CalendarEvent> skipOccurrence(CalendarEvent occurrence) => save(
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

  /// Takes back [skipOccurrence]. Once Google knows the day is off, the row stays as an ordinary changed day, so
  /// Google gets the event back.
  Future<void> undoSkip(CalendarEvent skipped, CalendarEvent occurrence) async {
    await writeInHousehold(ref, (session, transaction) async {
      final row = await CalendarEvent.db.findById(session, skipped.id!, transaction: transaction);
      if (row == null) return;
      if (row.googleSyncedAt == null) {
        await CalendarEvent.db.deleteRow(session, row, transaction: transaction);
        return;
      }
      await row
          .copyWith(
            cancelled: false,
            endsAt: occurrence.endsAt,
            place: occurrence.place,
            notes: occurrence.notes,
            updatedAt: clock.now().toUtc(),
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
