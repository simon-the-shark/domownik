import "package:clock/clock.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/features/onboarding/api/onboarding_repository.dart";
import "package:domownik/providers/sync_request_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show Uuid;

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
    household = _Household(this, space);
  }

  @override
  late final _Household household;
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

    // The household and its founder arrive with the sync round that joining asks for.
    final founder = const Uuid().v7obj();
    container.listen(syncRequestsProvider, (_, _) async {
      final now = clock.now().toUtc();
      await Household.db.insertRow(fake.session, Household(name: "Dom", createdAt: now, spaceUuid: fake.userId));
      await Member.db.insertRow(
        fake.session,
        Member(userId: founder, name: "Szymon", slot: MemberSlot.a, joinedAt: now),
      );
    });

    await container.read(onboardingRepositoryProvider.notifier).join(code: "k7q2px", myName: " Ola ");

    expect(client.household.codes, ["k7q2px"]);
    final me = await Member.db.findFirstRow(fake.session, where: (t) => t.userId.equals(fake.userId));
    expect(me?.name, "Ola");
    expect(me?.slot, MemberSlot.b);
  });
}
