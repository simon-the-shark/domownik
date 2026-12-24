import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";

import "../api/trips_repository.dart";
import "../models/trip_view.dart";
import "../utils/trip_destination.dart";

/// Fetches the forecast for [view] when it is stale, and again when its place or days change (typed in the trip or in
/// its calendar event after the trip was planned). Returns that place.
String? useWeatherRefresh(TripView? view, TripsRepository repository) {
  final destination = view == null ? null : tripDestination(view);
  final wanted = (destination, view?.start, view?.end);
  // The place and days the weather was last asked for on this screen.
  final askedFor = useRef<(String?, DateTime?, DateTime?)?>(null);
  useEffect(() {
    if (view == null) return null;
    final changed = askedFor.value != null && askedFor.value != wanted;
    askedFor.value = wanted;
    unawaited(repository.refreshWeatherIfStale(view, changed: changed));
    return null;
  }, [view?.trip.id, wanted, view?.trip.weatherUpdatedAt == null]);
  return destination;
}
