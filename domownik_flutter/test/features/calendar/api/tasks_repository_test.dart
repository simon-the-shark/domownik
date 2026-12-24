import "package:domownik/features/calendar/api/tasks_repository.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik/utils/dates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/local_session.dart";
import "../../../testing/sync_phones.dart";

void main() {
  test("reopening a repeating task takes its next occurrence back; a double tap leaves one", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);
    final task = await Task.db.insertRow(
      fake.session,
      Task(title: "Śmieci", dueOn: DateTime.utc(2026, 12, 8), repeat: TaskRepeat.weekly, createdAt: DateTime.utc(2026)),
    );
    await repository.complete(task);
    await repository.complete(task);
    expect(await Task.db.count(fake.session), 2);

    await repository.reopen(task);
    final row = (await Task.db.find(fake.session)).single;
    expect((row.id, row.doneAt), (task.id, null));
  });

  test("reopening a task ticked late by an earlier version takes its next occurrence back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final doneAt = DateTime.utc(2026, 12, 20, 12);
    final task = await Task.db.insertRow(
      fake.session,
      Task(
        title: "Śmieci",
        dueOn: DateTime.utc(2026, 12),
        repeat: TaskRepeat.weekly,
        doneAt: doneAt,
        createdAt: DateTime.utc(2026),
      ),
    );
    // One step later, though that was in the past already, with an id of its own.
    await Task.db.insertRow(
      fake.session,
      Task(title: "Śmieci", dueOn: DateTime.utc(2026, 12, 8), repeat: TaskRepeat.weekly, createdAt: doneAt),
    );

    await container.read(tasksRepositoryProvider.notifier).reopen(task);
    final row = (await Task.db.find(fake.session)).single;
    expect((row.id, row.doneAt), (task.id, null));
  });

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

  test("the own list of a person who left is not shown, and is back when they are", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(tasksRepositoryProvider.notifier);
    container.listen(tasksRepositoryProvider, (_, _) {});
    await repository.add(title: "Oddać książki", ownerId: fake.partner.id);
    await repository.add(title: "Wynieść szkło", ownerId: null);
    IList<String>? shown() => container.read(tasksRepositoryProvider).value?.tasks.map((task) => task.title).toIList();
    Future<void> shows(List<String> titles) async {
      for (var i = 0; i < 200 && shown() != titles.lock; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(shown(), titles.lock);
    }

    await shows(["Oddać książki", "Wynieść szkło"]);

    await Member.db.updateRow(fake.session, fake.partner.copyWith(leftAt: DateTime.utc(2026, 12, 20)));
    await shows(["Wynieść szkło"]);

    await Member.db.updateRow(fake.session, fake.partner);
    await shows(["Oddać książki", "Wynieść szkło"]);
  });

  test("own and shared tasks change directly; repeating ones come back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);

    await repository.add(title: "Wynieść szkło", ownerId: null, dueOn: storeDay(today()), repeat: TaskRepeat.weekly);
    final task = (await Task.db.find(fake.session)).single;
    await repository.take(task);
    final mine = (await Task.db.findById(fake.session, task.id!))!;
    expect(mine.ownerId, fake.me.id);

    expect(await repository.complete(mine), isFalse);
    final rows = await Task.db.find(fake.session, orderBy: (t) => t.createdAt);
    expect(rows.length, 2);
    expect(rows.where((row) => row.doneAt == null).single.dueOn, storeDay(addDays(today(), 7)));
    expect(await TaskSuggestion.db.count(fake.session), 0);
  });

  test("a task keeps its day, repeat and note on every list it moves to", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);
    final due = DateTime.utc(2026, 12, 8);
    await repository.add(
      title: "Filtr",
      ownerId: fake.partner.id,
      dueOn: due,
      repeat: TaskRepeat.weekly,
      notes: "w kuchni",
    );
    final id = (await Task.db.find(fake.session)).single.id!;
    Future<Task> stored() async => (await Task.db.findById(fake.session, id))!;
    Future<void> isOn(UuidValue? owner) async {
      final task = await stored();
      expect(
        (task.ownerId, task.dueOn, task.repeat, task.notes, task.createdBy),
        (owner, due, TaskRepeat.weekly, "w kuchni", fake.me.id),
      );
    }

    expect(await repository.moveToShared(await stored()), isTrue);
    await repository.resolve((await TaskSuggestion.db.find(fake.session)).single, accept: true);
    await isOn(null);
    await repository.take(await stored());
    await isOn(fake.me.id);
    expect(await repository.moveToShared(await stored()), isFalse);
    await isOn(null);
  });

  test("a monthly task goes back to the 31st also after it moved to another list", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);
    await repository.add(title: "Czynsz", ownerId: null, dueOn: DateTime.utc(2099, 1, 31), repeat: TaskRepeat.monthly);
    Future<Task> open() async => (await Task.db.find(fake.session)).singleWhere((task) => task.doneAt == null);

    await repository.complete(await open());
    expect((await open()).dueOn, DateTime.utc(2099, 2, 28));
    await repository.take(await open());
    await repository.complete(await open());
    expect((await open()).dueOn, DateTime.utc(2099, 3, 31));
  });

  test("reopening leaves the next occurrence that got another day or list", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(tasksRepositoryProvider, (_, _) {});
    final repository = container.read(tasksRepositoryProvider.notifier);
    final changes = <Future<void> Function(Task next)>[
      repository.take,
      (next) => repository.save(next.copyWith(dueOn: DateTime.utc(2026, 12, 17)), before: next),
    ];
    for (final change in changes) {
      final task = await Task.db.insertRow(
        fake.session,
        Task(
          title: "Śmieci",
          dueOn: DateTime.utc(2026, 12, 8),
          repeat: TaskRepeat.weekly,
          createdAt: DateTime.utc(2026),
        ),
      );
      await repository.complete(task);
      final next = (await Task.db.find(fake.session)).singleWhere((row) => row.id != task.id);
      await change(next);
      await repository.reopen(task);
      expect((await Task.db.find(fake.session)).map((row) => row.id), unorderedEquals([task.id, next.id]));
      await Task.db.deleteWhere(fake.session, where: (t) => t.title.equals("Śmieci"));
    }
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

  test(
    "both phones check a repeating task off offline: one next task, also after it is opened and done again",
    () async {
      final mine = await FakeHousehold.create();
      final hers = await createLocalSession(mine.userId);
      TasksRepository repositoryOf(ProviderContainer container) =>
          (container..listen(tasksRepositoryProvider, (_, _) {})).read(tasksRepositoryProvider.notifier);
      final here = repositoryOf(mine.container());
      final there = repositoryOf(
        createContainer(
          overrides: [
            ...mine.overrides.where((override) => override != mine.overrides.last),
            syncSessionProvider.overrideWith((ref) => Future.syncValue(hers)),
          ],
        ),
      );
      final task = await Task.db.insertRow(
        mine.session,
        Task(
          title: "Śmieci",
          dueOn: DateTime.utc(2026, 12, 8),
          repeat: TaskRepeat.weekly,
          createdAt: DateTime.utc(2026),
        ),
      );
      Future<void> onBoth(int count) async {
        await syncPhones(mine.session, hers);
        for (final phone in [mine.session, hers]) {
          expect(await Task.db.count(phone), count);
        }
      }

      await onBoth(1);
      await here.complete(task);
      await there.complete(task);
      await onBoth(2);
      await here.reopen(task);
      await onBoth(1);
      await there.complete(task);
      await onBoth(2);
    },
  );
}
