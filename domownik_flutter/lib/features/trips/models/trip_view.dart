import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";
import "../../../utils/trip_detection.dart";

/// A trip with its days: the calendar event's when it is linked (moved in Google, the trip follows), else its own.
typedef TripView = ({Trip trip, DateTime start, DateTime end, CalendarEvent? event});

/// [trip] with the days of its [event], unless that one is gone.
TripView tripView(Trip trip, CalendarEvent? event) {
  if (event == null || event.deletedAt != null) {
    return (trip: trip, start: readDay(trip.startsOn), end: readDay(trip.endsOn), event: null);
  }
  final (:start, :end) = eventDays(event);
  return (trip: trip, start: start, end: end, event: event);
}
