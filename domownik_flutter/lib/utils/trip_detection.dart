import "package:domownik_client/domownik_client.dart";

import "../config/trips_config.dart";
import "dates.dart";
import "fold_text.dart";

/// The first and last local day of [event] (an all-day event keeps its stored days).
({DateTime start, DateTime end}) eventDays(CalendarEvent event) {
  if (event.allDay) {
    final start = readDay(event.startsAt);
    return (start: start, end: readDay(event.endsAt ?? event.startsAt));
  }
  final start = dateOnly(event.startsAt.toLocal());
  final endsAt = event.endsAt;
  return (start: start, end: endsAt == null ? start : dateOnly(endsAt.toLocal()));
}

/// An event worth packing for: it spans more than one day (a party past midnight is not one), or its title says it is a trip ("Urlop", "Wyjazd do…").
/// Cancelled days, series and the partner's private events are left out.
bool looksLikeTrip(CalendarEvent event) {
  if (event.cancelled || event.busyOnly || event.deletedAt != null || event.recurrence != null) return false;
  final days = eventDays(event);
  final endsAt = event.endsAt;
  final short = !event.allDay && endsAt != null && endsAt.difference(event.startsAt) < TripsConfig.shortestNightAway;
  if (days.end.isAfter(days.start) && !short) return true;
  final words = foldText(event.title).split(RegExp("[^a-z0-9]+"));
  return words.any((word) => TripsConfig.keywords.any(word.startsWith));
}
