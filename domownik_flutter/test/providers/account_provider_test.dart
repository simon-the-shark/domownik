import "package:domownik/core/serverpod_client.dart";
import "package:domownik/providers/account_provider.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";

class _Account extends EndpointAccount {
  _Account(super.caller, this.log);

  final List<String> log;
  var fails = false;

  @override
  Future<void> delete() async {
    if (fails) throw const ServerpodClientNetworkException("offline");
    log.add("account");
  }
}

class _Client extends Client {
  _Client(List<String> log) : super("http://localhost:0/") {
    _account = _Account(this, log);
  }

  late final _Account _account;

  @override
  _Account get account => _account;
}

class _Auth extends FakeAuth {
  _Auth(super.userId, this.log);

  final List<String> log;

  @override
  Future<void> signOut() async => log.add("sign out");
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<String> log;
  late _Client client;
  late ProviderContainer container;

  setUp(() async {
    log = [];
    client = _Client(log);
    addTearDown(client.close);
    // The keychain is broken: that must not keep the person signed in to an account that is gone.
    const channel = MethodChannel("plugins.it_nomads.com/flutter_secure_storage");
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: "locked"));
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    SharedPreferences.setMockInitialValues({
      "server.url": "https://dom.example.com/",
      "settings.theme": "dark",
      "diabetyk24.orders": "[]",
      "google.calendar.known": "{}",
    });
    container = createContainer(
      overrides: [
        serverpodClientProvider.overrideWithValue(client),
        authProvider.overrideWith(() => _Auth(fixtureHouseholdState().userId, log)),
        householdStateProvider.overrideWith((ref) => Stream.value(fixtureHouseholdState())),
        localDataEraserProvider.overrideWithValue(() async => log.add("erase")),
      ],
    )..listen(householdStateProvider, (_, _) {});
    await container.read(householdStateProvider.future);
  });

  test("the account goes first, then the session and what this device kept about the person", () async {
    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);

    await container.read(accountActionsProvider.notifier).delete();

    expect(log, ["account", "sign out", "erase"]);
    expect((await SharedPreferences.getInstance()).getKeys(), {"server.url", "settings.theme"});
  });

  test("nothing is deleted while changes may be waiting to be sent, or when the server says no", () async {
    container.read(syncStatusProvider.notifier).report(SyncStatus.offline);
    await expectLater(container.read(accountActionsProvider.notifier).delete(), throwsA(isA<NotSyncedException>()));

    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    client.account.fails = true;
    await expectLater(
      container.read(accountActionsProvider.notifier).delete(),
      throwsA(isA<ServerpodClientNetworkException>()),
    );
    expect(log, isEmpty);
    expect((await SharedPreferences.getInstance()).getKeys(), hasLength(4));
  });
}
