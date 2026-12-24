import "package:clock/clock.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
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

  test("a person who left disappears once their row syncs in as gone", () async {
    final fake = await FakeHousehold.create();
    await Member.db.updateRow(fake.session, fake.partner.copyWith(leftAt: clock.now().toUtc()));
    final container = fake.container();

    final state = await readAsync(container, householdStateProvider, container.read(householdStateProvider.future));

    expect(state.members.map((member) => member.name), ["Szymon"]);
    expect(state.departed.map((member) => member.name), ["Ola"]);
    expect(state.partner, isNull);
  });

  test("is empty before onboarding, once a sync round has finished", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final container = fake.container();
    final future = readAsync(container, householdStateProvider, container.read(householdStateProvider.future));
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    final state = await future;

    expect(state.household, isNull);
    expect(state.me, isNull);
  });

  test("an empty database on a new phone waits for the first sync instead of reporting no household", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final container = fake.container();
    container.read(syncStatusProvider.notifier).report(SyncStatus.pending);
    final future = readAsync(container, householdStateProvider, container.read(householdStateProvider.future));
    await pumpEventQueue();
    expect(container.read(householdStateProvider).hasValue, isFalse);

    // The first sync round brings the household founded on the other phone. In one transaction: on a busy machine the
    // first query can still be running here, and it must not see the household without its member.
    final now = clock.now().toUtc();
    await fake.session.db.transactionForUser(fake.userId, (transaction) async {
      await Household.db.insertRow(
        fake.session,
        Household(name: "Dom", createdAt: now),
        transaction: transaction,
      );
      await Member.db.insertRow(
        fake.session,
        Member(userId: fake.userId, name: "Szymon", slot: MemberSlot.a, joinedAt: now),
        transaction: transaction,
      );
    });
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    final state = await future;

    expect(state.household?.name, "Dom");
    expect(state.me?.name, "Szymon");
  });

  test("a household without me in it waits for the first sync: my row may still be on its way", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final now = clock.now().toUtc();
    await Household.db.insertRow(fake.session, Household(name: "Dom", createdAt: now));
    final container = fake.container();
    container.read(syncStatusProvider.notifier).report(SyncStatus.pending);
    final future = readAsync(container, householdStateProvider, container.read(householdStateProvider.future));
    await pumpEventQueue();
    expect(container.read(householdStateProvider).hasValue, isFalse);

    await Member.db.insertRow(
      fake.session,
      Member(userId: fake.userId, name: "Szymon", slot: MemberSlot.a, joinedAt: now),
    );
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    expect((await future).me?.name, "Szymon");
  });

  test("householdReady waits until the household with me in it is in the local database", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final container = fake.container();
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    var ready = false;
    final future = householdReady(container.read(_refProvider)).then((_) => ready = true);
    await pumpEventQueue();
    expect(ready, isFalse);

    final now = clock.now().toUtc();
    await Household.db.insertRow(fake.session, Household(name: "Dom", createdAt: now));
    await pumpEventQueue();
    expect(ready, isFalse, reason: "the household is there, but I haven't joined it yet");

    await Member.db.insertRow(
      fake.session,
      Member(userId: fake.userId, name: "Ola", slot: MemberSlot.b, joinedAt: now),
    );
    expect(await future.timeout(const Duration(seconds: 5)), isTrue);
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
