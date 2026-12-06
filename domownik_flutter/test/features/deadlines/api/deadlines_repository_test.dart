import "package:clock/clock.dart";
import "package:domownik/features/deadlines/api/deadlines_repository.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("dealing with a yearly deadline creates the next one; undo takes it back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(deadlinesRepositoryProvider.notifier);
    container.listen(deadlinesRepositoryProvider, (_, _) {});

    await repository.save(
      Deadline(
        title: "OC i AC auta",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2026, 12, 10),
        repeat: DeadlineRepeat.yearly,
        createdAt: clock.now().toUtc(),
      ),
    );
    final deadline = (await Deadline.db.find(fake.session)).single;

    final next = await repository.markDone(deadline);
    expect(next?.dueOn, DateTime.utc(2027, 12, 10));
    expect(await Deadline.db.count(fake.session, where: (t) => t.doneAt.equals(null)), 1);

    await repository.undoDone(deadline, next);
    final rows = await Deadline.db.find(fake.session);
    expect(rows.single.doneAt, isNull);
    expect(rows.single.dueOn, DateTime.utc(2026, 12, 10));
  });
}
