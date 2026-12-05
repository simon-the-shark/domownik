import "dart:async";

import "package:domownik/core/notifications.dart";
import "package:domownik/models/reminder.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/providers/reminders_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../testing/fake_household.dart";

class _FakeNotifications extends AppNotifications {
  final scheduled = <List<Reminder>>[];

  @override
  Future<void> replaceAll(List<Reminder> reminders) async => scheduled.add(reminders);
}

void main() {
  test("reschedules when the deadlines change", () async {
    final notifications = _FakeNotifications();
    final deadlines = StreamController<IList<Deadline>>();
    addTearDown(deadlines.close);
    final container = ProviderContainer(
      overrides: [
        ...widgetTestOverrides(),
        appNotificationsProvider.overrideWithValue(notifications),
        activeDeadlinesProvider.overrideWith((ref) => deadlines.stream),
        medicinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
      ],
    );
    addTearDown(container.dispose);
    container.listen(remindersProvider, (_, _) {});

    deadlines.add(const IListConst([]));
    await pumpEventQueue();
    expect(notifications.scheduled, hasLength(1));
    final before = notifications.scheduled.single.length;

    deadlines.add(
      [
        Deadline(
          title: "OC",
          type: DeadlineType.carInsurance,
          dueOn: DateTime.now().toUtc().add(const Duration(days: 60)),
          repeat: DeadlineRepeat.yearly,
          createdAt: DateTime.utc(2026),
        ),
      ].lock,
    );
    await pumpEventQueue();
    expect(notifications.scheduled, hasLength(2));
    expect(notifications.scheduled.last.length, before + 3);
  });
}
