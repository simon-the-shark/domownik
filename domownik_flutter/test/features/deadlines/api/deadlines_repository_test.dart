import "package:domownik/config/reminder_config.dart";
import "package:domownik/features/deadlines/api/deadlines_repository.dart";
import "package:domownik/providers/deadline_reminders_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/eventually.dart";
import "../../../testing/fake_household.dart";

void main() {
  test("reminder days per type: defaults, then the household's own", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(deadlineReminderDaysProvider, (_, _) {});

    var days = await container.read(deadlineReminderDaysProvider.future);
    expect(days[DeadlineType.passport]?.toList(), ReminderConfig.deadlineDaysBefore);

    await container.read(deadlinesRepositoryProvider.notifier).setReminderDays(DeadlineType.passport, [7, 60, 7]);
    await eventually(
      () => expect(container.read(deadlineReminderDaysProvider).value?[DeadlineType.passport]?.toList(), [60, 7]),
    );
    days = await container.read(deadlineReminderDaysProvider.future);
    expect(days[DeadlineType.carInsurance]?.toList(), ReminderConfig.deadlineDaysBefore);
    expect(await DeadlineReminder.db.count(fake.session), 1);
  });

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
