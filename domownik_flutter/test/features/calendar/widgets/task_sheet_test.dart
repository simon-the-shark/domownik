import "package:domownik/features/calendar/api/tasks_repository.dart";
import "package:domownik/features/calendar/models/tasks_data.dart";
import "package:domownik/features/calendar/widgets/task_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeTasksRepository extends TasksRepository {
  final calls = <String>[];
  Task? saved;

  @override
  Stream<TasksData> build() => Stream.value(const TasksData());

  @override
  Future<void> save(Task task, {required Task before}) async {
    calls.add("save");
    saved = task;
  }

  @override
  Future<bool> moveToShared(Task task) async {
    calls.add("move");
    return false;
  }
}

Future<_FakeTasksRepository> _pump(WidgetTester tester) async {
  final household = fixtureHouseholdState();
  final repository = _FakeTasksRepository();
  final task = Task(
    id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
    title: "Filtr",
    ownerId: household.me!.id,
    dueOn: DateTime.utc(2026, 12, 8),
    repeat: TaskRepeat.none,
    createdAt: DateTime.utc(2026, 12),
  );
  await pumpApp(
    tester,
    TaskSheet(
      task: task,
      household: household,
      onResult: (_, {required deleted, required requested}) => repository.calls.add("result"),
    ),
    overrides: [...widgetTestOverrides(), tasksRepositoryProvider.overrideWith(() => repository)],
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets("what was changed in the sheet goes with the task to the shared list", (tester) async {
    final repository = await _pump(tester);
    await act.tap(spotText(t.calendar.tasks.repeat.daily));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.calendar.tasks.sheet.moveToShared));
    await tester.pumpAndSettle();
    expect(repository.calls, ["save", "move", "result"]);
    expect((repository.saved!.dueOn, repository.saved!.repeat), (DateTime.utc(2026, 12, 8), TaskRepeat.daily));
  });

  testWidgets("a task without a title is not moved", (tester) async {
    final repository = await _pump(tester);
    await tester.enterText(find.byType(EditableText).first, "");
    await act.tap(spotText(t.calendar.tasks.sheet.moveToShared));
    await tester.pumpAndSettle();
    expect(repository.calls, isEmpty);
    spot<TaskSheet>().existsOnce();
  });
}
