import "package:clock/clock.dart";
import "package:domownik/core/notifications.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/partner_notices_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/create_container.dart";
import "../testing/eventually.dart";
import "../testing/fake_household.dart";
import "../testing/fake_notifications.dart";

void main() {
  test("a task from the partner on my list and a request about it show a notice once", () async {
    final fake = await FakeHousehold.create();
    final notifications = FakeNotifications();
    final container = createContainer(
      overrides: [...fake.overrides, appNotificationsProvider.overrideWithValue(notifications)],
    );
    container.listen(partnerNoticesProvider, (_, _) {});
    await container.read(partnerNoticesProvider.future);

    final later = clock.now().toUtc().add(const Duration(seconds: 1));
    final task = await Task.db.insertRow(
      fake.session,
      Task(
        title: "Odebrać paczkę",
        ownerId: fake.me.id,
        repeat: TaskRepeat.none,
        createdBy: fake.partner.id,
        createdAt: later,
      ),
    );
    // Her own task on her list: no notice.
    await Task.db.insertRow(
      fake.session,
      Task(
        title: "Jej",
        ownerId: fake.partner.id,
        repeat: TaskRepeat.none,
        createdBy: fake.partner.id,
        createdAt: later,
      ),
    );
    await eventually(
      () => expect(notifications.shown.map((notice) => notice.title), [t.reminders.taskForYou(name: "Ola")]),
    );

    await TaskSuggestion.db.insertRow(
      fake.session,
      TaskSuggestion(
        taskId: task.id!,
        kind: TaskSuggestionKind.complete,
        requestedBy: fake.partner.id!,
        createdAt: later,
      ),
    );
    await eventually(
      () => expect(notifications.shown.map((notice) => notice.title), [
        t.reminders.taskForYou(name: "Ola"),
        t.reminders.suggestion.complete(name: "Ola"),
      ]),
    );
  });
}
