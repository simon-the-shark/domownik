import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";

part "events_repository.g.dart";

/// Events of the household calendar ("Dom") and of each person, by start time.
@riverpod
class EventsRepository extends _$EventsRepository {
  @override
  Stream<IList<CalendarEvent>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* CalendarEvent.db.watch(session, orderBy: (t) => t.startsAt).map((rows) => rows.toIList());
  }

  /// Inserts a new event (no id) or updates an existing one.
  Future<void> save(CalendarEvent event) => writeInHousehold(
    ref,
    (session, transaction) => event.id == null
        ? CalendarEvent.db.insertRow(session, event.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : CalendarEvent.db.updateRow(session, event, transaction: transaction),
  );

  Future<void> delete(CalendarEvent event) => writeInHousehold(
    ref,
    (session, transaction) => CalendarEvent.db.deleteRow(session, event, transaction: transaction),
  );

  Future<void> restore(CalendarEvent event) => writeInHousehold(
    ref,
    (session, transaction) => CalendarEvent.db.insertRow(session, event.copyWith(id: null), transaction: transaction),
  );
}
