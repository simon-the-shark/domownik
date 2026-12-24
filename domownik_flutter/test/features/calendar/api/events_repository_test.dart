import "package:domownik/features/calendar/api/events_repository.dart";
import "package:domownik/utils/google_event_mapping.dart";
import "package:domownik/utils/recurrence.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("undoing the deletion of a series brings back its skipped and changed days", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container()..listen(eventsRepositoryProvider, (_, _) {});
    final repository = container.read(eventsRepositoryProvider.notifier);
    final from = DateTime(2026, 12);
    final to = DateTime(2027);
    Future<List<(String, int)>> shown() async => [
      for (final event in expandEvents(await CalendarEvent.db.find(fake.session), from, to))
        (event.title, event.startsAt.toLocal().day),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

    final series = await repository.save(
      CalendarEvent(
        title: "Basen",
        startsAt: DateTime(2026, 12, 2, 18).toUtc(),
        allDay: false,
        recurrence: recurrenceOf(RepeatFrequency.weekly),
        createdAt: DateTime.utc(2026),
      ),
    );
    final days = expandEvents([series], from, to);
    await repository.skipOccurrence(days[1]);
    await repository.save(
      days[2].copyWith(
        id: null,
        title: "Basen z Olą",
        recurringEventId: (await CalendarEvent.db.find(fake.session)).map((row) => row.recurringEventId).nonNulls.first,
      ),
    );
    final before = await shown();
    expect(before, [("Basen", 2), ("Basen z Olą", 16), ("Basen", 23), ("Basen", 30)]);

    final deleted = await repository.delete(series);
    expect(await CalendarEvent.db.count(fake.session), 0);

    await repository.restore(series, days: deleted);
    expect(await shown(), before);
  });

  group("a changed day of a series", () {
    late FakeHousehold fake;
    late EventsRepository repository;
    late CalendarEvent series;
    late CalendarEvent changed;
    Future<List<CalendarEvent>> days() async =>
        expandEvents(await CalendarEvent.db.find(fake.session), DateTime(2026, 12), DateTime(2026, 12, 20))
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

    setUp(() async {
      fake = await FakeHousehold.create();
      final container = fake.container()..listen(eventsRepositoryProvider, (_, _) {});
      repository = container.read(eventsRepositoryProvider.notifier);
      series = await repository.save(
        CalendarEvent(
          title: "Basen",
          startsAt: DateTime(2026, 12, 2, 18).toUtc(),
          allDay: false,
          recurrence: recurrenceOf(RepeatFrequency.weekly),
          createdAt: DateTime.utc(2026),
        ),
      );
      changed = await repository.save(
        CalendarEvent(
          title: "Basen z Olą",
          startsAt: DateTime(2026, 12, 9, 20).toUtc(),
          endsAt: DateTime(2026, 12, 9, 21).toUtc(),
          allDay: false,
          notes: "Czepki",
          recurringEventId: googleIdOf(series.id!),
          originalStartsAt: DateTime(2026, 12, 9, 18).toUtc(),
          createdAt: DateTime.utc(2026),
        ),
      );
    });

    test("left out: the planned one doesn't come back in its place, and undo has all of it", () async {
      final skipped = await repository.skipOccurrence(changed);
      expect((await days()).map((event) => event.title), ["Basen", "Basen"]);

      // Google answers with a day that is only off.
      await CalendarEvent.db.updateRow(
        fake.session,
        skipped.copyWith(title: "", googleSyncedAt: skipped.updatedAt)..notes = null,
      );
      await repository.undoSkip(skipped, changed);
      final back = (await days())[1];
      expect((back.title, back.notes, back.startsAt), ("Basen z Olą", "Czepki", changed.startsAt));
      expect(back.endsAt, changed.endsAt);
    });

    test("stays that day when the whole series moves to another hour", () async {
      await repository.save(series.copyWith(startsAt: DateTime(2026, 12, 2, 19).toUtc()), before: series);
      expect((await days()).map((event) => (event.title, event.startsAt.toLocal())), [
        ("Basen", DateTime(2026, 12, 2, 19)),
        ("Basen z Olą", DateTime(2026, 12, 9, 20)),
        ("Basen", DateTime(2026, 12, 16, 19)),
      ]);
    });

    test("goes away with the repeating", () async {
      await repository.save(series.copyWith()..recurrence = null, before: series);
      expect((await CalendarEvent.db.find(fake.session)).single.id, series.id);
    });
  });
}
