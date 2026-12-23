import "package:domownik/config/reminder_config.dart";
import "package:domownik/features/deadlines/api/deadline_categories_repository.dart";
import "package:domownik/models/deadline_category_info.dart";
import "package:domownik/providers/deadline_categories_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/eventually.dart";
import "../../../testing/fake_household.dart";

void main() {
  late ProviderContainer container;
  late DeadlineCategoriesRepository repository;

  IList<DeadlineCategoryInfo> categories() =>
      container.read(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
  Iterable<DeadlineCategoryInfo> visible() => categories().where((category) => !category.hidden);
  DeadlineCategoryInfo builtIn(DeadlineType kind) => categories().firstWhere((category) => category.kind == kind);

  setUp(() async {
    final fake = await FakeHousehold.create();
    container = fake.container();
    container.listen(deadlineCategoriesProvider, (_, _) {});
    repository = container.read(deadlineCategoriesRepositoryProvider.notifier);
    await container.read(deadlineCategoriesProvider.future);
  });

  test("built-in categories: one for insurance, one for identity documents, default reminders", () {
    final kinds = categories().map((category) => category.kind).toList();
    expect(kinds.first, DeadlineType.carInsurance);
    expect(kinds, isNot(contains(DeadlineType.passport)));
    expect(kinds, isNot(contains(DeadlineType.drivingLicence)));
    expect(builtIn(DeadlineType.idCard).daysBefore.toList(), ReminderConfig.deadlineDaysBefore);
  });

  test("rename, reminders, hide and restore a built-in category", () async {
    await repository.edit(builtIn(DeadlineType.carInsurance), name: "Polisy", icon: "car");
    await eventually(() => expect(builtIn(DeadlineType.carInsurance).name, "Polisy"));
    await repository.setReminderDays(builtIn(DeadlineType.carInsurance), [7, 60, 7]);
    await eventually(() => expect(builtIn(DeadlineType.carInsurance).daysBefore.toList(), [60, 7]));
    expect(builtIn(DeadlineType.carInsurance).icon, "car");

    await repository.remove(builtIn(DeadlineType.carInsurance));
    await eventually(() => expect(builtIn(DeadlineType.carInsurance).hidden, isTrue));
    await repository.restore(builtIn(DeadlineType.carInsurance));
    await eventually(() => expect(builtIn(DeadlineType.carInsurance).hidden, isFalse));
    expect(builtIn(DeadlineType.carInsurance).name, "Polisy");

    await repository.remove(builtIn(DeadlineType.other));
    expect(builtIn(DeadlineType.other).hidden, isFalse);
  });

  test("own categories are added, reordered and deleted", () async {
    await repository.add(name: "Kocioł", icon: "wrench", position: visible().length);
    await eventually(() => expect(visible().last.name, "Kocioł"));
    final ordered = visible().toList();
    await repository.reorder([ordered.last, ...ordered.take(ordered.length - 1)]);
    await eventually(() {
      expect(visible().first.name, "Kocioł");
      expect(visible().elementAt(1).kind, DeadlineType.carInsurance);
    });

    final boiler = categories().firstWhere((category) => category.name == "Kocioł");
    await repository.remove(boiler);
    await eventually(() => expect(categories().where((category) => category.name == "Kocioł"), isEmpty));

    await repository.restore(boiler);
    await eventually(() => expect(visible().first.name, "Kocioł"));
    expect(visible().first.id, boiler.id, reason: "its deadlines still point to it");
  });
}
