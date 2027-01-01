import "package:domownik/core/serverpod_client.dart";
import "package:domownik/core/tomojdom_login_store.dart";
import "package:domownik/features/apartment/api/tomojdom_connection.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/create_container.dart";
import "../../../testing/eventually.dart";
import "../../../testing/fake_household.dart";

class _Apartment extends EndpointApartment {
  _Apartment(super.caller);

  final asked = <UuidValue>[];

  /// Null: no internet.
  int? userNumber;
  var connected = true;
  ApartmentError? error;
  ApartmentError? refuses;
  final signIns = <(int, String)>[];

  ApartmentStatus _status(int number) =>
      ApartmentStatus(connected: connected, userNumber: number, communities: [], error: error);

  @override
  Future<ApartmentStatus> connect(UuidValue space, int userNumber, String password) async {
    signIns.add((userNumber, password));
    if (refuses case final reason?) throw ApartmentException(reason: reason);
    this.userNumber = userNumber;
    connected = true;
    error = null;
    return _status(userNumber);
  }

  @override
  Future<ApartmentStatus> syncNow(UuidValue space) async {
    if (error case final reason?) throw ApartmentException(reason: reason);
    return _status(userNumber!);
  }

  @override
  Future<ApartmentStatus> disconnect(UuidValue space) async {
    connected = false;
    return _status(0);
  }

  @override
  Future<ApartmentStatus> status(UuidValue spaceUuid) async {
    asked.add(spaceUuid);
    final number = userNumber;
    if (number == null) throw Exception("offline");
    return _status(number);
  }
}

class _LoginStore extends TomojdomLoginStore {
  TomojdomLogin? login;

  @override
  Future<TomojdomLogin?> read() async => login;

  @override
  Future<void> write(TomojdomLogin login) async => this.login = login;

  @override
  Future<void> clear() async => login = null;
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
  late _LoginStore store;

  setUp(() async {
    fake = await FakeHousehold.create();
    client = _Client();
    addTearDown(client.close);
    store = _LoginStore();
    container = createContainer(
      overrides: [
        ...fake.overrides,
        serverpodClientProvider.overrideWithValue(client),
        patientClientProvider.overrideWithValue(client),
        tomojdomLoginStoreProvider.overrideWithValue(store),
      ],
    );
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

  group("a session ToMojDom ended", () {
    TomojdomConnection connection() => container.read(tomojdomConnectionProvider.notifier);
    ApartmentStatus status() => container.read(tomojdomConnectionProvider).value!;

    setUp(() async {
      await connection().connect(7, "haslo");
      client.apartment.signIns.clear();
      client.apartment.error = ApartmentError.sessionExpired;
    });

    test("is opened again without asking for the password", () async {
      container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
      await eventually(() => expect(client.apartment.signIns, [(7, "haslo")]));
      await eventually(() => expect(status().error, isNull));
      await connection().refresh();
      expect(client.apartment.signIns, hasLength(1));
    });

    test("is opened again by reading ToMojDom now", () async {
      await connection().syncNow();
      expect(client.apartment.signIns, [(7, "haslo")]);
      expect(status().error, isNull);
    });

    test("with a password that changed is tried once, then the person is asked", () async {
      client.apartment.refuses = ApartmentError.signInFailed;
      await connection().refresh();
      await connection().refresh();
      expect(client.apartment.signIns, hasLength(1));
      expect(status().error, ApartmentError.sessionExpired);
      expect(store.login, isNull);
    });

    test("while the portal is down keeps the password for later", () async {
      client.apartment.refuses = ApartmentError.unreachable;
      await connection().refresh();
      client.apartment.refuses = null;
      await connection().refresh();
      expect(client.apartment.signIns, hasLength(2));
      expect(status().error, isNull);
    });

    test("of another account, or of another person's login, is left alone", () async {
      client.apartment.userNumber = 8;
      await connection().refresh();
      store.login = (owner: const Uuid().v4(), userNumber: 8, password: "x");
      await connection().refresh();
      expect(client.apartment.signIns, isEmpty);
      expect(store.login, isNull);
    });
  });

  test("disconnecting forgets the password, here and on the other person's phone", () async {
    final connection = container.read(tomojdomConnectionProvider.notifier);
    await connection.connect(7, "haslo");
    expect(store.login?.password, "haslo");
    await connection.disconnect();
    expect(store.login, isNull);

    await connection.connect(7, "haslo");
    client.apartment.connected = false;
    await connection.refresh();
    expect(store.login, isNull);
  });
}
