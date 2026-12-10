import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../config/trips_config.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/trip_detection.dart";
import "../models/trip_view.dart";

part "trips_provider.g.dart";

/// Every trip with its days (following its calendar event), the soonest first.
@riverpod
Stream<IList<TripView>> trips(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Trip.db.watch(session, orderBy: (t) => t.startsOn, alsoTriggerOnTables: [CalendarEvent.t]).asyncMap((
    trips,
  ) async {
    final ids = {for (final trip in trips) ?trip.eventId};
    final events = ids.isEmpty
        ? const <CalendarEvent>[]
        : await CalendarEvent.db.find(session, where: (t) => t.id.inSet(ids));
    final views = [
      for (final trip in trips)
        switch (events.where((event) => event.id == trip.eventId && event.deletedAt == null).firstOrNull) {
          final event? => (trip: trip, start: eventDays(event).start, end: eventDays(event).end, event: event),
          null => (trip: trip, start: readDay(trip.startsOn), end: readDay(trip.endsOn), event: null),
        },
    ]..sort((a, b) => a.start.compareTo(b.start));
    return views.toIList();
  });
}

/// The trip with [id], or null when it is gone.
@riverpod
Future<TripView?> trip(Ref ref, String id) async {
  final all = await ref.watch(tripsProvider.future);
  return all.where((view) => view.trip.id.toString() == id).firstOrNull;
}

/// Events of the next weeks that look like trips and have none planned yet: the "W kalendarzu" suggestions.
@riverpod
Stream<IList<CalendarEvent>> tripSuggestions(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* CalendarEvent.db.watch(session, orderBy: (t) => t.startsAt, alsoTriggerOnTables: [Trip.t]).asyncMap((
    events,
  ) async {
    final planned = {for (final trip in await Trip.db.find(session)) ?trip.eventId};
    final from = today();
    final until = addDays(from, TripsConfig.lookAheadDays);
    return [
      for (final event in events)
        if (!planned.contains(event.id) && looksLikeTrip(event))
          if (eventDays(event) case (:final start, :final end) when !end.isBefore(from) && !start.isAfter(until)) event,
    ].toIList();
  });
}
