import "package:clock/clock.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/sync_request_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";

class _Household extends EndpointHousehold {
  _Household(super.caller);

  final left = <UuidValue>[];

  @override
  Future<void> leave(UuidValue spaceUuid) async => left.add(spaceUuid);

  final removed = <(UuidValue, UuidValue)>[];

  @override
  Future<void> removeMember(UuidValue spaceUuid, UuidValue userId) async => removed.add((spaceUuid, userId));
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _household = _Household(this);
  }

  late final _Household _household;

  @override
  _Household get household => _household;
}

void main() {
  late FakeHousehold fake;
  late _Client client;
  late ProviderContainer container;

  setUp(() async {
    fake = await FakeHousehold.create();
    client = _Client();
    addTearDown(client.close);
    container = createContainer(overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)]);
    final household = (await Household.db.findFirstRow(fake.session))!;
    await Household.db.updateRow(fake.session, household.copyWith(spaceUuid: fake.userId));
  });

  test("leaving asks the server, then waits until sync takes the household off the phone", () async {
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    // The sync round that leaving asks for hides the household.
    container.listen(syncRequestsProvider, (_, _) async {
      await Household.db.deleteRow(fake.session, (await Household.db.findFirstRow(fake.session))!);
    });

    await container.read(householdActionsProvider.notifier).leave();

    expect(client.household.left, [fake.userId]);
    expect(await Household.db.findFirstRow(fake.session), isNull);
  });

  test("leaving is refused while changes may be waiting to be sent", () async {
    container.read(syncStatusProvider.notifier).report(SyncStatus.offline);

    await expectLater(container.read(householdActionsProvider.notifier).leave(), throwsA(isA<NotSyncedException>()));
    expect(client.household.left, isEmpty);
  });

  test("taking someone out asks the server and for a sync round", () async {
    var rounds = 0;
    container.listen(syncRequestsProvider, (_, _) => rounds++);

    await container.read(householdActionsProvider.notifier).removeMember(fake.partner);

    expect(client.household.removed, [(fake.userId, fake.partner.userId)]);
    expect(rounds, 1);
  });

  group("a side of the settlement left free", () {
    Future<Member> addJan() => Member.db.insertRow(
      fake.session,
      Member(userId: const Uuid().v7obj(), name: "Jan", slot: MemberSlot.other, joinedAt: clock.now().toUtc()),
    );

    test("goes to someone in the household, whose payments so far stay outside the balance", () async {
      final jan = await addJan();
      final expense = await Expense.db.insertRow(
        fake.session,
        Expense(
          title: "Pizza",
          amount: 6000,
          currency: "PLN",
          category: ExpenseCategory.groceries,
          spentOn: DateTime.utc(2026, 11, 3),
          payerId: jan.id,
          split: SplitKind.household,
          shareA: 3000,
          shareB: 3000,
          createdAt: clock.now().toUtc(),
        ),
      );
      await Member.db.updateRow(fake.session, fake.me.copyWith(leftAt: clock.now().toUtc()));

      await container.read(householdActionsProvider.notifier).settleWith(jan);

      expect((await Member.db.findById(fake.session, jan.id!))!.slot, MemberSlot.a);
      expect((await Expense.db.findById(fake.session, expense.id!))!.payerId, isNull);
    });

    test("is not given while both are taken", () async {
      final jan = await addJan();
      await container.read(householdActionsProvider.notifier).settleWith(jan);
      expect((await Member.db.findById(fake.session, jan.id!))!.slot, MemberSlot.other);
    });
  });

  test("who can take whom out, and who can settle with whom", () {
    Member member(String name, MemberSlot slot) => Member(
      id: const Uuid().v7obj(),
      userId: const Uuid().v7obj(),
      name: name,
      slot: slot,
      joinedAt: DateTime.utc(2026),
    );
    final (a, b, c) = (member("A", MemberSlot.a), member("B", MemberSlot.b), member("C", MemberSlot.other));
    HouseholdState seenBy(Member me, List<Member> all) =>
        HouseholdState.of(userId: me.userId, household: null, all: all);
    List<bool> removable(Member me) => [
      for (final other in [a, b, c]) seenBy(me, [a, b, c]).canRemove(other),
    ];

    expect(removable(a), [false, true, true]);
    expect(removable(b), [false, false, true]);
    expect(removable(c), [false, false, false]);
    expect(seenBy(a, [a, b, c]).canSettleWith(c), isFalse);

    final withoutA = [a.copyWith(leftAt: DateTime.utc(2026, 12)), b, c];
    expect(seenBy(b, withoutA).canSettleWith(c), isTrue);
    expect(seenBy(c, withoutA).canSettleWith(c), isFalse);
    expect(seenBy(b, withoutA).canSettleWith(b), isFalse);
  });
}
