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

  /// Deletes an event; a series takes its changed and cancelled days with it.
  Future<void> delete(CalendarEvent event) async {
    await writeInHousehold(ref, (session, transaction) async {
      if (event.recurrence != null) {
        final seriesId = event.googleEventId ?? googleIdOf(event.id!);
        await CalendarEvent.db.deleteWhere(
          session,
          where: (t) => t.recurringEventId.equals(seriesId),
          transaction: transaction,
        );
      }
      await CalendarEvent.db.deleteRow(session, event, transaction: transaction);
    });
    _schedule();
  }

  /// Leaves out one day of a series ([occurrence] as unfolded by `expandEvents`); returns the row that says so.
  Future<CalendarEvent> skipOccurrence(CalendarEvent occurrence) => save(
    CalendarEvent(
      title: occurrence.title,
      startsAt: occurrence.startsAt,
      allDay: occurrence.allDay,
      memberId: occurrence.memberId,
      googleCalendarId: occurrence.googleCalendarId,
      recurringEventId: occurrence.googleEventId ?? googleIdOf(occurrence.id!),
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

  Future<void> restore(CalendarEvent event) async {
    await writeInHousehold(
      ref,
      (session, transaction) => CalendarEvent.db.insertRow(
        session,
        event.copyWith(id: null, googleSyncedAt: null, updatedAt: clock.now().toUtc())..googleEventId = null,
        transaction: transaction,
      ),
    );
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
