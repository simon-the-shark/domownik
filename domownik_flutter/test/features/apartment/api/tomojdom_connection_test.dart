import "package:domownik/core/serverpod_client.dart";
import "package:domownik/features/apartment/api/tomojdom_connection.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

class _Apartment extends EndpointApartment {
  _Apartment(super.caller);

  final asked = <UuidValue>[];

  /// Null: no internet.
  int? userNumber;

  @override
  Future<ApartmentStatus> status(UuidValue spaceUuid) async {
    asked.add(spaceUuid);
    final number = userNumber;
    if (number == null) throw Exception("offline");
    return ApartmentStatus(connected: true, userNumber: number, communities: []);
  }
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _apartment = _Apartment(this);
  }

  late final _Apartment _apartment;

  @override
  _Apartment get apartment => _apartment;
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
    container.listen(tomojdomConnectionProvider, (_, _) {});
    await container.read(householdStateProvider.future);
    await container.read(tomojdomConnectionProvider.future);
  });

  int? shown() => container.read(tomojdomConnectionProvider).value?.userNumber;

  test("a status unknown without internet is asked for again once sync is back", () async {
    expect(client.apartment.asked, isNotEmpty);
    expect(shown(), isNull);

    client.apartment.userNumber = 7;
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    for (var i = 0; i < 50 && shown() == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(shown(), 7);
  });

  test("a refresh takes over what changed on the server and keeps the known status when it fails", () async {
    final connection = container.read(tomojdomConnectionProvider.notifier);
    client.apartment.userNumber = 7;
    await connection.refresh();
    client.apartment.userNumber = 8;
    await connection.refresh();
    expect(shown(), 8);
    client.apartment.userNumber = null;
    await connection.refresh();
    expect(shown(), 8);
  });

  test("another household starts over", () async {
    client.apartment.userNumber = 7;
    await container.read(tomojdomConnectionProvider.notifier).refresh();
    final other = const Uuid().v7obj();
    final household = (await Household.db.findFirstRow(fake.session))!;
    client.apartment.asked.clear();
    final asked = container.listen(householdStateProvider, (_, _) {});
    addTearDown(asked.close);
    await Household.db.updateRow(fake.session, household.copyWith(spaceUuid: other));
    for (var i = 0; i < 50 && client.apartment.asked.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(client.apartment.asked, [other]);
  });
}
