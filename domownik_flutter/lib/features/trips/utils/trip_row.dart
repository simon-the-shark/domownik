import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../models/trip_form.dart";

/// The row to save from the form: [before] with its changes, or a new trip. A trip planned from a calendar event
/// ([linked]) keeps its stored days: the event's count. A new place or new days need new weather, unless it was set by
/// hand.
Trip tripRow(
  Trip? before, {
  required TripForm form,
  required DateTime start,
  required DateTime end,
  required bool linked,
}) {
  final base =
      before ?? Trip(title: "", startsOn: storeDay(start), endsOn: storeDay(end), createdAt: clock.now().toUtc());
  final destination = form.destination.blankToNull;
  final row = base.copyWith(
    title: form.title.trim(),
    destination: destination,
    startsOn: linked ? base.startsOn : storeDay(start),
    endsOn: linked ? base.endsOn : storeDay(end),
  );
  final moved = row.startsOn != before?.startsOn || row.endsOn != before?.endsOn;
  if ((moved || destination != before?.destination) && row.weatherSource != TripWeatherSource.manual) {
    row.weatherUpdatedAt = null;
  }
  return row;
}
