import "package:clock/clock.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/features/onboarding/api/onboarding_repository.dart";
import "package:domownik/providers/sync_request_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

/// The server accepts every code and answers with [space].
class _Household extends EndpointHousehold {
  _Household(super.caller, this.space);

  final UuidValue space;
  final codes = <String>[];

  @override
  Future<UuidValue> joinWithCode(String code) async {
    codes.add(code);
    return space;
  }
}

class _Client extends Client {
  _Client(UuidValue space) : super("http://localhost:0/") {
    _household = _Household(this, space);
  }

  late final _Household _household;

  @override
  _Household get household => _household;
}

void main() {
  test("joining asks the background sync for a round, waits for the household and joins as B", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    // The personal space stands in for the shared one: the local database knows it without a grant from the server.
    final client = _Client(fake.userId);
    addTearDown(client.close);
    final container = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    );
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);

    // The household and its founder arrive with the sync round that joining asks for: in one transaction, like the sync
    // engine writes everything a round brings for a space.
    final founder = const Uuid().v7obj();
    container.listen(syncRequestsProvider, (_, _) async {
      final now = clock.now().toUtc();
      await fake.session.db.transactionForUser(fake.userId, (transaction) async {
        await Household.db.insertRow(
          fake.session,
          Household(name: "Dom", createdAt: now, spaceUuid: fake.userId),
          transaction: transaction,
        );
        await Member.db.insertRow(
          fake.session,
          Member(userId: founder, name: "Szymon", slot: MemberSlot.a, joinedAt: now),
          transaction: transaction,
        );
      });
    });

    await container.read(onboardingRepositoryProvider.notifier).join(code: "k7q2px", myName: " Ola ");

    expect(client.household.codes, ["k7q2px"]);
    final me = await Member.db.findFirstRow(fake.session, where: (t) => t.userId.equals(fake.userId));
    expect(me?.name, "Ola");
    expect(me?.slot, MemberSlot.b);
  });

  /// Joins a household where [others] are already listed; returns the signed-in person's rows after it.
  Future<List<Member>> joinWith(List<Member> Function(UuidValue me) others) async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final client = _Client(fake.userId);
    addTearDown(client.close);
    final container = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    );
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    container.listen(syncRequestsProvider, (_, _) async {
      final now = clock.now().toUtc();
      await fake.session.db.transactionForUser(fake.userId, (transaction) async {
        await Member.db.insert(fake.session, others(fake.userId), transaction: transaction);
        await Household.db.insertRow(
          fake.session,
          Household(name: "Dom", createdAt: now, spaceUuid: fake.userId),
          transaction: transaction,
        );
      });
    });
    await container.read(onboardingRepositoryProvider.notifier).join(code: "k7q2px", myName: "Ola");
    return Member.db.find(fake.session, where: (t) => t.userId.equals(fake.userId));
  }

  test("founding for an account that has a household already, but no member row, enters that household", () async {
    final fake = await FakeHousehold.create(withHousehold: false);
    final now = clock.now().toUtc();
    await Household.db.insertRow(fake.session, Household(name: "Dom", createdAt: now, spaceUuid: fake.userId));
    await Member.db.insertRow(
      fake.session,
      Member(userId: const Uuid().v7obj(), name: "Szymon", slot: MemberSlot.a, joinedAt: now),
    );
    SharedPreferences.setMockInitialValues({});
    final client = _Client(fake.userId);
    addTearDown(client.close);
    final container = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    );

    await container.read(onboardingRepositoryProvider.notifier).createHousehold(name: "Nowy", myName: " Ola ");

    expect((await Household.db.find(fake.session)).single.name, "Dom");
    final me = await Member.db.findFirstRow(fake.session, where: (t) => t.userId.equals(fake.userId));
    expect((me?.name, me?.slot), ("Ola", MemberSlot.b));
  });

  final joinedAt = DateTime.utc(2026, 12);
  final leftAt = DateTime.utc(2026, 12, 20);
  final founder = Member(userId: const Uuid().v7obj(), name: "Szymon", slot: MemberSlot.a, joinedAt: joinedAt);

  test("coming back brings the person's own row back instead of adding a second one", () async {
    final id = const Uuid().v7obj();
    final rows = await joinWith(
      (me) => [
        founder,
        Member(id: id, userId: me, name: "Aleksandra", slot: MemberSlot.b, joinedAt: joinedAt, leftAt: leftAt),
      ],
    );

    expect(rows.single.id, id);
    expect(rows.single.leftAt, isNull);
    expect(rows.single.name, "Ola");
    expect(rows.single.slot, MemberSlot.b);
  });

  test("the next person to join after B left is B", () async {
    final rows = await joinWith(
      (_) => [
        founder,
        Member(userId: const Uuid().v7obj(), name: "Ala", slot: MemberSlot.b, joinedAt: joinedAt, leftAt: leftAt),
      ],
    );

    expect(rows.single.slot, MemberSlot.b);
  });

  test("the next person to join after the founder left takes their side", () async {
    final rows = await joinWith(
      (_) => [
        founder.copyWith(leftAt: leftAt),
        Member(userId: const Uuid().v7obj(), name: "Ala", slot: MemberSlot.b, joinedAt: joinedAt),
      ],
    );

    expect(rows.single.slot, MemberSlot.a);
  });
}
