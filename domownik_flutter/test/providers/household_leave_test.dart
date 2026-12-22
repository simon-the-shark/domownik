import "package:domownik/core/serverpod_client.dart";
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
}
