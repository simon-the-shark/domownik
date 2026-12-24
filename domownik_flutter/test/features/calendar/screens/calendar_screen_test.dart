import "package:clock/clock.dart";
import "package:domownik/features/calendar/api/events_repository.dart";
import "package:domownik/features/calendar/api/tasks_repository.dart";
import "package:domownik/features/calendar/calendar.dart";
import "package:domownik/features/calendar/models/tasks_data.dart";
import "package:domownik/features/calendar/widgets/meeting_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _household = fixtureHouseholdState();
final _created = DateTime.utc(2026, 12);
final _taskId = UuidValue.fromString("01900000-0000-7000-8000-000000000401");

class _FakeEvents extends EventsRepository {
  final deleted = <CalendarEvent>[];

  @override
  Future<List<CalendarEvent>> delete(CalendarEvent event) async {
    deleted.add(event);
    return const [];
  }

  @override
  Stream<IList<CalendarEvent>> build() => Stream.value(
    [
      CalendarEvent(
        title: "Kolacja u rodziców Oli",
        startsAt: DateTime(2026, 12, 5, 18, 30).toUtc(),
        endsAt: DateTime(2026, 12, 5, 21).toUtc(),
        allDay: false,
        memberId: _household.partner!.id,
        createdAt: _created,
      ),
      CalendarEvent(
        title: "Zebranie roczne",
        startsAt: DateTime(2026, 12, 8, 18).toUtc(),
        endsAt: DateTime(2026, 12, 8, 20).toUtc(),
        allDay: false,
        place: "Świetlica",
        notes: "https://example.com/z\nZ ToMojDom",
        createdAt: _created,
      ),
    ].toIList(),
  );
}

class _DoneTasks extends TasksRepository {
  @override
  Stream<TasksData> build() => Stream.value(
    TasksData(
      tasks: [
        for (final (title, day) in [("Zakupy", 4), ("Pranie", 1)])
          Task(
            id: UuidValue.fromString("01900000-0000-7000-8000-00000000050$day"),
            title: title,
            ownerId: _household.me!.id,
            repeat: TaskRepeat.none,
            createdAt: _created,
            doneAt: DateTime.utc(2026, day == 1 ? 11 : 12, day),
          ),
      ].toIList(),
    ),
  );
}

class _FakeTasks extends TasksRepository {
  final answers = <bool>[];

  @override
  Stream<TasksData> build() => Stream.value(
    TasksData(
      tasks: [
        Task(
          id: _taskId,
          title: "Kupić prezent dla mamy",
          ownerId: _household.me!.id,
          repeat: TaskRepeat.none,
          createdAt: _created,
        ),
        Task(title: "Odpowietrzyć grzejniki", repeat: TaskRepeat.none, createdAt: _created),
      ].toIList(),
      openSuggestions: [
        TaskSuggestion(
          taskId: _taskId,
          kind: TaskSuggestionKind.complete,
          requestedBy: _household.partner!.id!,
          createdAt: _created,
        ),
      ].toIList(),
    ),
  );

  @override
  Future<void> resolve(TaskSuggestion suggestion, {required bool accept}) async => answers.add(accept);
}

void main() {
  testWidgets("a meeting from ToMojDom can be read and deleted, not edited", (tester) async {
    final events = _FakeEvents();
    await withClock(Clock.fixed(DateTime(2026, 12, 8, 9)), () async {
      await pumpApp(
        tester,
        CalendarScreen(onOpenDeadlines: () {}, onOpenMedicine: () {}, onCamera: () {}, onPlanTrip: (_) {}),
        overrides: [
          ...widgetTestOverrides(),
          eventsRepositoryProvider.overrideWith(() => events),
          tasksRepositoryProvider.overrideWith(_FakeTasks.new),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();
      await act.tap(spotText("Zebranie roczne"));
      await tester.pumpAndSettle();
      final sheet = spot<MeetingSheet>()..existsOnce();
      sheet.spotText(t.calendar.meeting.whenUntil(day: "8 grudnia", start: "18:00", end: "20:00")).existsOnce();
      sheet.spotText("Świetlica").existsOnce();
      sheet.spotText("https://example.com/z").existsOnce();
      sheet.spot<EditableText>().doesNotExist();
      spotText(t.common.save).doesNotExist();

      await act.tap(sheet.spotText(t.common.delete));
      await tester.pump(const Duration(milliseconds: 500));
      expect(events.deleted.single.title, "Zebranie roczne");
      spotText(t.common.undo).existsOnce();
      hideUndoSnackbar();
      await tester.pumpAndSettle();
    });
  });

  testWidgets("shows the day, the lists and the partner's request", (tester) async {
    usePhoneSize(tester);
    final tasks = _FakeTasks();
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        CalendarScreen(onOpenDeadlines: () {}, onOpenMedicine: () {}, onCamera: () {}, onPlanTrip: (_) {}),
        overrides: [
          ...widgetTestOverrides(),
          eventsRepositoryProvider.overrideWith(_FakeEvents.new),
          tasksRepositoryProvider.overrideWith(() => tasks),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();

      spotText("Kolacja u rodziców Oli").existsOnce();
      spotText(t.calendar.tasks.request.complete(name: "Ola", task: "Kupić prezent dla mamy")).existsOnce();
      spotText(t.calendar.tasks.take).doesNotExist();

      await act.tap(spotText(t.calendar.tasks.accept));
      expect(tasks.answers, [true]);

      await act.tap(spotText(t.calendar.tasks.shared));
      await tester.pumpAndSettle();
      spotText("Odpowietrzyć grzejniki").existsOnce();
      spotText(t.calendar.tasks.take).existsOnce();
    });
  });

  testWidgets("checked tasks: the last week first, older ones on request", (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        CalendarScreen(onOpenDeadlines: () {}, onOpenMedicine: () {}, onCamera: () {}, onPlanTrip: (_) {}),
        window: const Size(390, 1600),
        overrides: [
          ...widgetTestOverrides(),
          eventsRepositoryProvider.overrideWith(_FakeEvents.new),
          tasksRepositoryProvider.overrideWith(_DoneTasks.new),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();
      await act.tap(spotText(t.calendar.tasks.doneCount(n: 2)));
      await tester.pumpAndSettle();
      spotText("Zakupy").existsOnce();
      spotText("Pranie").doesNotExist();

      await act.tap(spotText(t.calendar.tasks.showOlder));
      await tester.pumpAndSettle();
      spotText("Pranie").existsOnce();
      spotText(t.calendar.tasks.showOlder).doesNotExist();
    });
  });

  testWidgets("the month view shows the month's events and picks a day", (tester) async {
    usePhoneSize(tester);
    await withClock(Clock.fixed(DateTime(2026, 12, 1, 9)), () async {
      await pumpApp(
        tester,
        CalendarScreen(onOpenDeadlines: () {}, onOpenMedicine: () {}, onCamera: () {}, onPlanTrip: (_) {}),
        overrides: [
          ...widgetTestOverrides(),
          eventsRepositoryProvider.overrideWith(_FakeEvents.new),
          tasksRepositoryProvider.overrideWith(_FakeTasks.new),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();
      spotText("Kolacja u rodziców Oli").doesNotExist();

      await act.tap(spotText(t.calendar.view.month));
      await tester.pumpAndSettle();
      spotText("grudzień 2026", whole: true).existsOnce();
      spotText("Kolacja u rodziców Oli").existsOnce();

      await act.tap(spotText("5", whole: true));
      await tester.pumpAndSettle();
      // The chip in the grid and the row of the day's agenda.
      spotText("Kolacja u rodziców Oli").existsExactlyNTimes(2);

      await act.tap(spotIcon(AppIcons.caretRight).first());
      await tester.pumpAndSettle();
      spotText("styczeń 2027", whole: true).existsOnce();
    });
  });

  testWidgets("Dziś lists the coming week under its dates", (tester) async {
    usePhoneSize(tester);
    await withClock(Clock.fixed(DateTime(2026, 12, 4, 9)), () async {
      await pumpApp(
        tester,
        SingleChildScrollView(child: TodayCalendar(onOpenCalendar: () {})),
        overrides: [
          ...widgetTestOverrides(),
          eventsRepositoryProvider.overrideWith(_FakeEvents.new),
          tasksRepositoryProvider.overrideWith(_FakeTasks.new),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();

      spotText(t.calendar.today.upcomingTitle).existsOnce();
      spotText(t.calendar.today.upcomingTomorrow(day: "5 grudnia")).existsOnce();
      spotText("Kolacja u rodziców Oli").existsOnce();
      spotText(t.calendar.today.upcomingEmpty).doesNotExist();
    });
  });
}
