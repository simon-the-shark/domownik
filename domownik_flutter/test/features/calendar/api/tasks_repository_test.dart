import "package:domownik/features/calendar/api/tasks_repository.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("changes on the partner's list are requests the owner accepts", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);

    await repository.add(title: "Zadzwonić do hydraulika", ownerId: fake.partner.id);
    final task = (await Task.db.find(fake.session)).single;
    expect(task.createdBy, fake.me.id);

    expect(await repository.complete(task), isTrue);
    expect(await repository.complete(task), isTrue);
    final suggestion = (await TaskSuggestion.db.find(fake.session)).single;
    expect((suggestion.kind, suggestion.requestedBy), (TaskSuggestionKind.complete, fake.me.id));
    expect((await Task.db.findById(fake.session, task.id!))?.doneAt, isNull);

    await repository.resolve(suggestion, accept: true);
    final done = (await Task.db.findById(fake.session, task.id!))!;
    expect(done.doneBy, fake.me.id);
    expect((await TaskSuggestion.db.findById(fake.session, suggestion.id!))?.accepted, isTrue);
  });

  test("own and shared tasks change directly; repeating ones come back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);

    await repository.add(
      title: "Wynieść szkło",
      ownerId: null,
      dueOn: DateTime.utc(2026, 12, 3),
      repeat: TaskRepeat.weekly,
    );
    final task = (await Task.db.find(fake.session)).single;
    await repository.take(task);
    final mine = (await Task.db.findById(fake.session, task.id!))!;
    expect(mine.ownerId, fake.me.id);

    expect(await repository.complete(mine), isFalse);
    final rows = await Task.db.find(fake.session, orderBy: (t) => t.createdAt);
    expect(rows.length, 2);
    expect(rows.where((row) => row.doneAt == null).single.dueOn, DateTime.utc(2026, 12, 10));
    expect(await TaskSuggestion.db.count(fake.session), 0);
  });

  test("acting on my own task answers the other person's open requests about it", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);

    await repository.add(title: "Wymienić filtr", ownerId: fake.me.id);
    final task = (await Task.db.find(fake.session)).single;
    final now = DateTime.now().toUtc();
    for (final kind in [TaskSuggestionKind.complete, TaskSuggestionKind.delete]) {
      await TaskSuggestion.db.insertRow(
        fake.session,
        TaskSuggestion(taskId: task.id!, kind: kind, requestedBy: fake.partner.id!, createdAt: now),
      );
    }

    expect(await repository.complete(task), isFalse);
    final answered = await TaskSuggestion.db.find(fake.session, orderBy: (t) => t.createdAt);
    expect(answered.every((request) => request.resolvedAt != null), isTrue);
    expect(
      {for (final request in answered) request.kind: request.accepted},
      {TaskSuggestionKind.complete: true, TaskSuggestionKind.delete: false},
    );
  });
}
