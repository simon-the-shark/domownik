import "package:domownik/features/deadlines/api/deadlines_repository.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/local_session.dart";
import "../../../testing/sync_phones.dart";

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

    await repository.markDone(deadline);
    expect(await repository.markDone(deadline), isNull);
    expect(await Deadline.db.count(fake.session), 2);

    await repository.undoDone(deadline);
    final row = (await Deadline.db.find(fake.session)).single;
    expect((row.id, row.doneAt), (deadline.id, null));
  });

  test("putting back a deadline dealt with in an earlier version takes the next one back", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(deadlinesRepositoryProvider.notifier);
    final doneAt = DateTime.utc(2026, 12, 20, 12);
    Deadline policy(DateTime dueOn, {required DateTime createdAt, DateTime? doneAt}) => Deadline(
      title: "OC",
      type: DeadlineType.carInsurance,
      dueOn: dueOn,
      repeat: DeadlineRepeat.yearly,
      createdAt: createdAt,
      doneAt: doneAt,
    );
    final deadline = await Deadline.db.insertRow(
      fake.session,
      policy(DateTime.utc(2027, 1, 10), createdAt: DateTime.utc(2026), doneAt: doneAt),
    );
    await Deadline.db.insertRow(fake.session, policy(DateTime.utc(2028, 1, 10), createdAt: doneAt));

    await repository.undoDone(deadline);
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

  test("both phones deal with it offline: one next deadline, also after an undo and once more", () async {
    final mine = await FakeHousehold.create();
    final hers = await createLocalSession(mine.userId);
    final here = mine.container().read(deadlinesRepositoryProvider.notifier);
    final there = createContainer(
      overrides: [
        ...mine.overrides.where((override) => override != mine.overrides.last),
        syncSessionProvider.overrideWith((ref) => Future.syncValue(hers)),
      ],
    ).read(deadlinesRepositoryProvider.notifier);
    final deadline = await Deadline.db.insertRow(
      mine.session,
      Deadline(
        title: "OC",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 10),
        repeat: DeadlineRepeat.yearly,
        createdAt: DateTime.utc(2026),
      ),
    );
    Future<void> onBoth(int open, int done) async {
      await syncPhones(mine.session, hers);
      for (final phone in [mine.session, hers]) {
        final rows = await Deadline.db.find(phone);
        expect(
          (rows.where((row) => row.doneAt == null).length, rows.where((row) => row.doneAt != null).length),
          (open, done),
        );
      }
    }

    await onBoth(1, 0);
    await here.markDone(deadline);
    await there.markDone(deadline);
    await onBoth(1, 1);
    await here.undoDone(deadline);
    await onBoth(1, 0);
    expect((await there.markDone(deadline))?.dueOn, DateTime.utc(2028, 1, 10));
    await onBoth(1, 1);
  });

  test("put back later, it leaves a next deadline that was changed meanwhile", () async {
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
    final next = (await repository.markDone(deadline))!;
    await repository.save(next.copyWith(dueOn: DateTime.utc(2028, 1, 5)), before: next);

    await repository.undoDone(deadline);

    final open = await Deadline.db.find(fake.session, where: (t) => t.doneAt.equals(null), orderBy: (t) => t.dueOn);
    expect(open.map((row) => row.dueOn), [DateTime.utc(2027, 1, 10), DateTime.utc(2028, 1, 5)]);
    expect(await repository.markDone(deadline), isNull);
    expect(await Deadline.db.count(fake.session), 2);
  });
}
