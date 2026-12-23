import "dart:async";

import "package:domownik/models/deadline_category_info.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik/providers/deadline_categories_provider.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/providers/reminders_provider.dart";
import "package:domownik/providers/shopping_list_keys_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/fake_notifications.dart";

void main() {
  test("reschedules when the deadlines change", () async {
    final notifications = FakeNotifications();
    final deadlines = StreamController<IList<Deadline>>();
    addTearDown(deadlines.close);
    final container = ProviderContainer(
      overrides: [
        ...widgetTestOverrides(notifications: notifications),
        activeDeadlinesProvider.overrideWith((ref) => deadlines.stream),
        medicinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        deadlineCategoriesProvider.overrideWith((ref) => Future.syncValue(const IListConst<DeadlineCategoryInfo>([]))),
        shoppingListKeysProvider.overrideWith((ref) => Stream.value(const ISetConst({}))),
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

  test("signed out, nothing stays planned", () async {
    final notifications = FakeNotifications();
    final container = createContainer(overrides: widgetTestOverrides(signedIn: false, notifications: notifications))
      ..listen(remindersProvider, (_, _) {});

    expect(await container.read(remindersProvider.future), 0);
    expect(notifications.cancelled, 1);
    expect(notifications.scheduled, isEmpty);
  });
}
