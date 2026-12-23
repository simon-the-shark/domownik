import "package:domownik/features/deadlines/api/deadlines_repository.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("marking done by id (a notification button) moves a yearly deadline on", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final deadline = await Deadline.db.insertRow(
      fake.session,
      Deadline(
        title: "OC",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 10),
        repeat: DeadlineRepeat.yearly,
        createdAt: DateTime.utc(2026),
      ),
    );
    final repository = container.read(deadlinesRepositoryProvider.notifier);
    expect(await repository.markDoneById(deadline.id!), isNotNull);
    expect(await repository.markDoneById(deadline.id!), isNull);
    final open = await Deadline.db.find(fake.session, where: (t) => t.doneAt.equals(null));
    expect(open.single.dueOn, DateTime.utc(2028, 1, 10));
  });

  test("undo reopens the deadline and removes the next one; a double tap leaves one next deadline", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(deadlinesRepositoryProvider.notifier);
    final deadline = await Deadline.db.insertRow(
      fake.session,
      Deadline(
        title: "OC",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 10),
        repeat: DeadlineRepeat.yearly,
        createdAt: DateTime.utc(2026),
      ),
    );

    final next = await repository.markDone(deadline);
    expect(await repository.markDone(deadline), isNull);
    expect(await Deadline.db.count(fake.session), 2);

    await repository.undoDone(deadline, next);
    final row = (await Deadline.db.find(fake.session)).single;
    expect((row.id, row.doneAt), (deadline.id, null));
  });

  test("a double tap on a template adds one deadline; one dealt with can be added again", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(deadlinesRepositoryProvider.notifier);
    final template = Deadline(
      title: "Zmiana opon",
      type: DeadlineType.other,
      dueOn: DateTime.utc(2027, 4),
      repeat: DeadlineRepeat.once,
      createdAt: DateTime.utc(2026),
    );
    await Future.wait([repository.addTemplate(template), repository.addTemplate(template)]);
    final added = (await Deadline.db.find(fake.session)).single;

    await repository.markDone(added);
    await repository.addTemplate(template);
    expect(await Deadline.db.count(fake.session), 2);
  });

  test("a yearly deadline of 29 February comes back to that day in the next leap year", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(deadlinesRepositoryProvider.notifier);
    var deadline = await Deadline.db.insertRow(
      fake.session,
      Deadline(
        title: "Przegląd",
        type: DeadlineType.other,
        dueOn: DateTime.utc(2028, 2, 29),
        repeat: DeadlineRepeat.yearly,
        createdAt: DateTime.utc(2026),
      ),
    );
    final days = <DateTime>[];
    for (var year = 0; year < 5; year++) {
      deadline = (await repository.markDone(deadline))!;
      days.add(deadline.dueOn);
    }
    expect(days, [
      DateTime.utc(2029, 2, 28),
      DateTime.utc(2030, 2, 28),
      DateTime.utc(2031, 2, 28),
      DateTime.utc(2032, 2, 29),
      DateTime.utc(2033, 2, 28),
    ]);
  });
}
