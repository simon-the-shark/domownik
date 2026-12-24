import "package:clock/clock.dart";
import "package:domownik/core/notifications.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/partner_notices_provider.dart";
import "package:domownik/utils/next_due.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";
import "../testing/eventually.dart";
import "../testing/fake_household.dart";
import "../testing/fake_notifications.dart";

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  test("what came while the app was closed is announced once; a repeating task and a taken one are not news", () async {
    final fake = await FakeHousehold.create();
    Future<List<String>> run({List<String> expected = const []}) async {
      final notifications = FakeNotifications();
      final container = ProviderContainer(
        overrides: [...fake.overrides, appNotificationsProvider.overrideWithValue(notifications)],
      );
      addTearDown(container.dispose);
      container.listen(partnerNoticesProvider, (_, _) {});
      await container.read(partnerNoticesProvider.future);
      await eventually(() => expect(notifications.shown, hasLength(expected.length)));
      container.dispose();
      return notifications.shown.map((notice) => notice.body).toList();
    }

    Future<Task> add(String title, {UuidValue? id, UuidValue? owner, TaskRepeat repeat = TaskRepeat.none}) =>
        Task.db.insertRow(
          fake.session,
          Task(
            id: id,
            title: title,
            ownerId: owner,
            repeat: repeat,
            createdBy: fake.partner.id,
            createdAt: clock.now().toUtc(),
          ),
        );

    final old = await add("Dawne", owner: fake.me.id, repeat: TaskRepeat.weekly);
    expect(await run(), isEmpty);

    await add("Odebrać paczkę", owner: fake.me.id);
    await add("Dawne", id: nextRowId(old.id!), owner: fake.me.id, repeat: TaskRepeat.weekly);
    final shared = await add("Wynieść szkło");
    expect(await run(expected: ["Odebrać paczkę"]), ["Odebrać paczkę"]);

    await Task.db.updateRow(fake.session, shared.copyWith(ownerId: fake.me.id));
    expect(await run(), isEmpty);
  });
}
