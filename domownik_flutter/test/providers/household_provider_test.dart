import "package:clock/clock.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";

void main() {
  test("exposes the household, me and the partner", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();

    final state = await readAsync(container, householdStateProvider, container.read(householdStateProvider.future));

    expect(state.household?.name, "Dom");
    expect(state.me?.name, "Szymon");
    expect(state.partner?.name, "Ola");
    expect(state.ratioA, 6000);
    expect(state.slotOf(fake.partner.id), PersonSlot.b);
    expect(state.partner?.initial, "O");
  });

  test("is empty before onboarding", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final state = await (() {
      final container = fake.container();
      return readAsync(container, householdStateProvider, container.read(householdStateProvider.future));
    })();

    expect(state.household, isNull);
    expect(state.me, isNull);
  });

  test("rename changes the household's name, trimmed; a blank name is ignored", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final actions = container.read(householdActionsProvider.notifier);

    await actions.rename("  Dom na Krzykach ");
    expect((await Household.db.findFirstRow(fake.session))?.name, "Dom na Krzykach");

    await actions.rename("   ");
    expect((await Household.db.findFirstRow(fake.session))?.name, "Dom na Krzykach");
  });

  test("writeInHousehold writes in one transaction", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final ref = container.read(_refProvider);

    await writeInHousehold(ref, (session, transaction) async {
      await ShoppingItem.db.insertRow(
        session,
        ShoppingItem(name: "Mleko", section: ShopSection.dairy, source: ShoppingSource.manual, createdAt: clock.now()),
        transaction: transaction,
      );
    });

    final items = await ShoppingItem.db.find(fake.session);
    expect(items.single.name, "Mleko");
  });
}

final _refProvider = Provider<Ref>((ref) => ref);
