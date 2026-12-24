import "package:domownik/features/calendar/api/events_repository.dart";
import "package:domownik/features/calendar/widgets/event_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/recurrence.dart";
import "package:domownik/widgets/app_chip.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeEvents extends EventsRepository {
  _FakeEvents(this.rows);

  final List<CalendarEvent> rows;
  final List<CalendarEvent> saved = [];

  @override
  Stream<IList<CalendarEvent>> build() => Stream.value(rows.lock);

  @override
  Future<CalendarEvent> save(CalendarEvent event, {CalendarEvent? before}) async {
    saved.add(event);
    return event;
  }
}

final _series = CalendarEvent(
  id: UuidValue.fromString("01900000-0000-7000-8000-0000000000e1"),
  title: "Basen",
  startsAt: DateTime(2026, 12, 7, 18).toUtc(),
  endsAt: DateTime(2026, 12, 7, 19).toUtc(),
  allDay: false,
  recurrence: "RRULE:FREQ=WEEKLY;INTERVAL=2",
  createdAt: DateTime.utc(2026),
);

void main() {
  final t = LocaleSettings.instance.currentTranslations.calendar.event;

  Future<_FakeEvents> pump(WidgetTester tester, CalendarEvent? event) async {
    usePhoneSize(tester);
    final events = _FakeEvents([_series]);
    await pumpApp(
      tester,
      // The sheet closes itself when it has saved, so it needs a page under it.
      Navigator(
        onGenerateInitialRoutes: (_, _) => [
          PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox.shrink()),
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => EventSheet(
              event: event,
              day: DateTime(2026, 12, 5),
              household: fixtureHouseholdState(),
              onDeleted: (_, _) {},
              onSkipped: (_, _) {},
              onPlanTrip: (_) {},
            ),
          ),
        ],
      ),
      overrides: [...widgetTestOverrides(), eventsRepositoryProvider.overrideWith(() => events)],
    );
    await tester.pumpAndSettle();
    return events;
  }

  Finder chip(String label) => find.byWidgetPredicate((widget) => widget is AppChip && widget.label == label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tap(tester, find.text(LocaleSettings.instance.currentTranslations.common.save));

  testWidgets("a new event needs a start, a whole day doesn't", (tester) async {
    final events = await pump(tester, null);
    await tester.enterText(find.byType(EditableText).first, "Dentysta");
    await save(tester);
    expect(events.saved, isEmpty);
    expect(find.text(LocaleSettings.instance.currentTranslations.common.validation.time), findsOneWidget);

    await tap(tester, chip(t.allDayLabel));
    expect(find.text(t.startLabel), findsNothing);
    await tap(tester, chip(t.repeat.yearly));
    await save(tester);
    final saved = events.saved.single;
    expect((saved.title, saved.startsAt, saved.allDay), ("Dentysta", DateTime.utc(2026, 12, 5), true));
    expect((saved.recurrence, saved.memberId), ("RRULE:FREQ=YEARLY", fixtureHouseholdState().me!.id));
    expect(find.byType(EventSheet), findsNothing);
  });

  testWidgets("a day of a series changes alone, or the whole series with its own rule", (tester) async {
    final day = expandEvents([_series], DateTime(2026, 12, 20), DateTime(2026, 12, 30)).single;
    final events = await pump(tester, day);
    expect(chip(t.repeat.weekly), findsNothing);
    await save(tester);
    expect((events.saved.single.id, events.saved.single.recurrence), (null, null));
    expect(events.saved.single.originalStartsAt, day.startsAt);

    await tester.pumpWidget(const SizedBox.shrink());
    final again = await pump(tester, day);
    await tap(tester, chip(t.scopeSeries));
    // "Every two weeks" is none of the chips, and saving keeps it.
    for (final label in [t.repeat.none, t.repeat.weekly]) {
      expect(tester.widget<AppChip>(chip(label)).selected, isFalse);
    }
    await save(tester);
    final saved = again.saved.single;
    expect((saved.id, saved.recurrence, saved.startsAt), (_series.id, _series.recurrence, _series.startsAt));
  });

  testWidgets("a day changed before stays that day of the series", (tester) async {
    final changed = _series.copyWith(
      id: UuidValue.fromString("01900000-0000-7000-8000-0000000000e2"),
      recurringEventId: "s1",
      originalStartsAt: _series.startsAt,
    )..recurrence = null;
    final events = await pump(tester, changed);
    expect(find.text(t.whoLabel), findsNothing);
    expect(chip(t.repeat.weekly), findsNothing);
    expect(find.text(t.skipOccurrence), findsOneWidget);

    await save(tester);
    final saved = events.saved.single;
    expect((saved.id, saved.recurringEventId, saved.originalStartsAt), (changed.id, "s1", _series.startsAt));
  });
}
