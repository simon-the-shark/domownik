import "package:domownik/features/calendar/api/events_repository.dart";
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
}
