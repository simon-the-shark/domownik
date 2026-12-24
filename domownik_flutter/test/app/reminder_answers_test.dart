import "package:domownik/app/reminder_answers.dart";
import "package:domownik/core/notifications.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/dates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/fake_notifications.dart";

void main() {
  test("a snoozed reminder says how it stands tomorrow, and not at all once the deadline is dealt with", () async {
    final fake = await FakeHousehold.create();
    final notifications = FakeNotifications();
    final container = createContainer(
      overrides: [...fake.overrides, appNotificationsProvider.overrideWithValue(notifications)],
    );
    var opened = 0;
    Future<Deadline> due(int days) => Deadline.db.insertRow(
      fake.session,
      Deadline(
        title: "OC",
        type: DeadlineType.carInsurance,
        dueOn: storeDay(addDays(today(), days)),
        repeat: DeadlineRepeat.once,
        createdAt: DateTime.utc(2026),
      ),
    );
    Future<void> answer(Deadline deadline, String action) => answerReminder(container, (
      action: action,
      deadlineId: deadline.id!.uuid,
      title: "OC",
      body: "Termin za 7 dni",
    ), openDeadlines: () => opened++);

    final inAWeek = await due(7);
    await answer(inAWeek, AppNotifications.actionSnooze);
    await answer(await due(0), AppNotifications.actionSnooze);
    expect(notifications.snoozed.map((snoozed) => snoozed.body), [
      t.reminders.deadline(when: t.common.inDays(n: 6), day: formatDay(readDay(inAWeek.dueOn))),
      t.reminders.deadlineOverdue(day: formatDay(today())),
    ]);

    await answer(inAWeek, AppNotifications.actionDone);
    await answer(inAWeek, AppNotifications.actionSnooze);
    expect(notifications.snoozed, hasLength(2));

    await answer(inAWeek, AppNotifications.actionOpen);
    expect(opened, 1);
  });
}
