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
}
