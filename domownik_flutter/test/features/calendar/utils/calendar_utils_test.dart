import "package:clock/clock.dart";
import "package:domownik/features/calendar/models/agenda_entry.dart";
import "package:domownik/features/calendar/utils/agenda.dart";
import "package:domownik/features/calendar/utils/month.dart";
import "package:domownik/features/calendar/utils/task_labels.dart";
import "package:domownik/features/calendar/utils/task_lists.dart";
import "package:domownik/features/calendar/widgets/today_calendar.dart";
import "package:domownik/utils/next_due.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _created = DateTime.utc(2026, 12);

Task _task(String title, {DateTime? due, DateTime? doneAt, UuidValue? owner, TaskRepeat repeat = TaskRepeat.none}) =>
    Task(title: title, dueOn: due, doneAt: doneAt, ownerId: owner, repeat: repeat, createdAt: _created);

CalendarEvent _event(String title, DateTime startsAt, {DateTime? endsAt, bool allDay = false}) =>
    CalendarEvent(title: title, startsAt: startsAt, endsAt: endsAt, allDay: allDay, createdAt: _created);

void main() {
  test("agenda: all-day first, then by time, then tasks due that day", () {
    final day = DateTime(2026, 12, 5);
    final agenda = agendaFor(
      day,
      [
        _event("Kolacja", DateTime(2026, 12, 5, 18, 30).toUtc()),
        _event("Basen", DateTime(2026, 12, 5, 7, 30).toUtc()),
        _event("Wyjazd", DateTime.utc(2026, 12, 4), endsAt: DateTime.utc(2026, 12, 6), allDay: true),
        _event("Jutro", DateTime(2026, 12, 6, 10).toUtc()),
      ],
      [_task("Wynieść szkło", due: DateTime.utc(2026, 12, 5)), _task("Bez terminu")],
      medicines: [
        Medicine(
          name: "Sensory",
          kind: MedicineKind.diabetes,
          nextPurchaseOn: DateTime.utc(2026, 12, 5),
          prescriptionExpiresOn: DateTime.utc(2027),
          createdAt: _created,
        ),
      ],
    );
    expect(
      agenda.map(
        (entry) => switch (entry) {
          AgendaEvent(:final event) => event.title,
          AgendaDeadline(:final deadline) => deadline.title,
          AgendaMedicine(:final medicine, :final prescription) => "${medicine.name} $prescription",
          AgendaTask(:final task) => task.title,
        },
      ),
      ["Sensory false", "Wyjazd", "Basen", "Kolacja", "Wynieść szkło"],
    );
    expect(
      busyDays([_event("Wyjazd", DateTime.utc(2026, 12, 4), endsAt: DateTime.utc(2026, 12, 6), allDay: true)], []),
      {DateTime(2026, 12, 4), DateTime(2026, 12, 5), DateTime(2026, 12, 6)},
    );
  });

  test("multi-day events: which day of how many, whole days and events under way first", () {
    final trip = _event("Wyjazd", DateTime.utc(2026, 12, 4), endsAt: DateTime.utc(2026, 12, 6), allDay: true);
    final night = _event("Dyżur", DateTime(2026, 12, 4, 20).toUtc(), endsAt: DateTime(2026, 12, 7, 8).toUtc());
    final party = _event("Sylwester", DateTime(2026, 12, 5, 21).toUtc(), endsAt: DateTime(2026, 12, 6).toUtc());

    expect(spanOf(trip, DateTime(2026, 12, 5)), (n: 2, count: 3));
    expect(spanOf(_event("Basen", DateTime(2026, 12, 5, 7).toUtc()), DateTime(2026, 12, 5)), isNull);
    // Ending at midnight doesn't take the next day.
    expect(eventDays(party), [DateTime(2026, 12, 5)]);
    expect(eventDays(night).length, 4);
    expect(coversWholeDay(night, DateTime(2026, 12, 5)), isTrue);
    expect(coversWholeDay(night, DateTime(2026, 12, 4)), isFalse);
    expect(coversWholeDay(night, DateTime(2026, 12, 7)), isFalse);

    final lastDay = agendaFor(DateTime(2026, 12, 7), [
      _event("Basen", DateTime(2026, 12, 7, 7).toUtc()),
      night,
    ], []).map((entry) => (entry as AgendaEvent).event.title);
    expect(lastDay, ["Dyżur", "Basen"]);
  });

  test("next due dates", () {
    final due = DateTime.utc(2026, 1, 31);
    DateTime? next(DateTime? due, TaskRepeat repeat) => nextDue(due, repeat, doneOn: DateTime(2026, 1, 30));
    expect(next(due, TaskRepeat.none), isNull);
    expect(next(due, TaskRepeat.daily), DateTime.utc(2026, 2));
    expect(next(due, TaskRepeat.weekly), DateTime.utc(2026, 2, 7));
    expect(next(due, TaskRepeat.monthly), DateTime.utc(2026, 2, 28));
    expect(next(null, TaskRepeat.weekly), isNull);
  });

  test("a task done late comes back after the day it was done", () {
    final due = DateTime.utc(2026, 12);
    DateTime? next(TaskRepeat repeat, DateTime doneOn) => nextDue(due, repeat, doneOn: doneOn);
    expect(next(TaskRepeat.daily, DateTime(2026, 12, 5)), DateTime.utc(2026, 12, 6));
    expect(next(TaskRepeat.weekly, DateTime(2026, 12, 2)), DateTime.utc(2026, 12, 8));
    expect(next(TaskRepeat.weekly, DateTime(2026, 12, 8)), DateTime.utc(2026, 12, 15));
    expect(
      nextDue(DateTime.utc(2027, 1, 31), TaskRepeat.monthly, doneOn: DateTime(2027, 3, 5)),
      DateTime.utc(2027, 3, 31),
    );
  });

  test("a monthly task on the 31st goes back to its day after a short month", () {
    DateTime? next(DateTime previous, DateTime due) =>
        nextDue(due, TaskRepeat.monthly, doneOn: due, previousDue: previous);
    expect(next(DateTime.utc(2026, 1, 31), DateTime.utc(2026, 2, 28)), DateTime.utc(2026, 3, 31));
    expect(next(DateTime.utc(2026, 3, 31), DateTime.utc(2026, 4, 30)), DateTime.utc(2026, 5, 31));
    expect(next(DateTime.utc(2026, 1, 28), DateTime.utc(2026, 2, 28)), DateTime.utc(2026, 3, 28));
    expect(next(DateTime.utc(2026, 1, 10), DateTime.utc(2026, 2, 5)), DateTime.utc(2026, 3, 5));
  });

  test("lists: open by due date, checked ones go to the done section, the last week first", () {
    withClock(Clock.fixed(DateTime.utc(2026, 12, 5, 12)), () {
      final tasks = [
        _task("bez terminu"),
        _task("później", due: DateTime.utc(2026, 12, 10)),
        _task("wcześniej", due: DateTime.utc(2026, 12, 6)),
        _task("zrobione przed chwilą", doneAt: DateTime.utc(2026, 12, 5, 11)),
        _task("zrobione wczoraj", doneAt: DateTime.utc(2026, 12, 4, 18)),
        _task("zrobione dawno", doneAt: DateTime.utc(2026, 11, 20)),
      ];
      expect(tasksOnList(tasks, null).map((task) => task.title), ["wcześniej", "później", "bez terminu"]);
      final done = doneTasksOnList(tasks, null);
      expect(done.map((task) => task.title), ["zrobione przed chwilą", "zrobione wczoraj", "zrobione dawno"]);
      expect(recentlyDoneCount(done), 2);
    });
  });

  test("labels", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 12)), () {
      expect(dueLabel(_task("x", due: DateTime.utc(2026, 12, 6))), "na jutro");
      expect(dueLabel(_task("x", due: DateTime.utc(2026, 12, 11))), "do piątku");
      expect(dueLabel(_task("x", due: DateTime.utc(2026, 12, 24))), "do 24 grudnia");
      expect(dueLabel(_task("x", due: DateTime.utc(2026, 12))), "po terminie: 1 grudnia");
      expect(repeatLabel(TaskRepeat.weekly, DateTime.utc(2026, 12, 3)), "co tydzień, w czwartek");
    });
  });

  test("today's tasks: open and due by today, then done today", () {
    final day = DateTime(2026, 12, 5);
    final tasks = todayTasks([
      _task("Jutro", due: DateTime.utc(2026, 12, 6)),
      _task("Zaległe", due: DateTime.utc(2026, 12, 3)),
      _task("Bez daty"),
      _task("Zrobione dziś", due: DateTime.utc(2026, 12, 5), doneAt: DateTime(2026, 12, 5, 8).toUtc()),
      _task("Zrobione wczoraj", doneAt: DateTime(2026, 12, 4, 8).toUtc()),
    ], day);
    expect(tasks.map((task) => task.title), ["Zaległe", "Zrobione dziś"]);
  });

  test("month grid: whole weeks from the week of the 1st to the week of the last day", () {
    final december = monthGridDays(DateTime(2026, 12, 11));
    expect(december.first, DateTime(2026, 11, 30));
    expect(december.last, DateTime(2027, 1, 3));
    expect(december.length, 5 * DateTime.daysPerWeek);
    // February 2027 starts on a Monday and ends on a Sunday: exactly four weeks.
    expect(monthGridDays(DateTime(2027, 2)).length, 4 * DateTime.daysPerWeek);
    // March 2026 starts on a Sunday: six weeks.
    expect(monthGridDays(DateTime(2026, 3, 10)).length, 6 * DateTime.daysPerWeek);
  });
}
