import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

import "google_event_mapping.dart";
import "recurrence.dart";

/// The changed and skipped days of [series], as they are stored now. Another person's copy of the same event (one
/// Google id for both of you) keeps its own days.
Future<List<CalendarEvent>> seriesDays(
  DatabaseSession session,
  CalendarEvent series, {
  required Transaction transaction,
}) async {
  final googleId = series.googleEventId ?? googleIdOf(series.id!);
  final copies = await CalendarEvent.db.find(
    session,
    where: (t) => t.googleEventId.equals(googleId) & t.id.notEquals(series.id),
    transaction: transaction,
  );
  final index = SeriesIndex([series, ...copies]);
  final days = await CalendarEvent.db.find(
    session,
    where: (t) => t.recurringEventId.equals(googleId),
    transaction: transaction,
  );
  return [
    for (final day in days)
      if (index.of(day)?.id == series.id) day,
  ];
}
