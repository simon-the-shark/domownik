import "../models/trip_view.dart";

/// Where the trip goes: its own destination, else the place of its calendar event (added there after the trip was
/// planned). Null when neither is known, so there is no forecast to ask for.
String? tripDestination(TripView view) {
  for (final place in [view.trip.destination, view.event?.place]) {
    if (place != null && place.trim().isNotEmpty) return place.trim();
  }
  return null;
}
