import "package:domownik/config/cookidoo_config.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/features/shopping/api/cookidoo_repository.dart";
import "package:domownik/features/shopping/api/shopping_repository.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

class _Cookidoo extends EndpointCookidoo {
  _Cookidoo(super.caller);

  final synced = <List<(String, bool)>>[];
  final items = [CookidooItem(id: "i1", name: "ryż", isOwned: false, additional: false)];

  /// Runs while the app waits for the answer.
  Future<void> Function()? meanwhile;

  @override
  Future<CookidooStatus> status(UuidValue space) async => CookidooStatus(connected: true, pushAdditional: false);

  @override
  Future<CookidooList> sync(UuidValue space, List<CookidooChange> changes, List<String> add) async {
    synced.add([for (final change in changes) (change.id, change.isOwned)]);
    for (final change in changes) {
      items.singleWhere((item) => item.id == change.id).isOwned = change.isOwned;
    }
    final answer = [for (final item in items) item.copyWith()];
    await meanwhile?.call();
    return CookidooList(items: answer);
  }
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _cookidoo = _Cookidoo(this);
  }

  late final _Cookidoo _cookidoo;

  @override
  _Cookidoo get cookidoo => _cookidoo;
}

void main() {
  late FakeHousehold fake;
  late _Cookidoo remote;
  late Cookidoo cookidoo;
  late ShoppingRepository list;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    fake = await FakeHousehold.create();
    final client = _Client();
    addTearDown(client.close);
    remote = client.cookidoo;
    final ProviderContainer container = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    );
    final household = (await Household.db.findFirstRow(fake.session))!;
    await Household.db.updateRow(fake.session, household.copyWith(spaceUuid: fake.userId));
    container
      ..listen(cookidooProvider, (_, _) {})
      ..listen(shoppingRepositoryProvider, (_, _) {});
    await container.read(householdStateProvider.future);
    await container.read(cookidooProvider.future);
    cookidoo = container.read(cookidooProvider.notifier);
    list = container.read(shoppingRepositoryProvider.notifier);
  });

  Future<List<ShoppingItem>> stored() => ShoppingItem.db.find(fake.session);

  test("a tick made while Cookidoo answers is kept and sent with the next sync", () async {
    await cookidoo.sync();
    remote.meanwhile = () async => list.setChecked(await stored(), checked: true);
    await cookidoo.sync();
    expect((await stored()).single.checkedAt, isNotNull);

    remote.meanwhile = null;
    await cookidoo.sync();
    expect(remote.synced.last, [("i1", true)]);
    expect((await stored()).single.checkedAt, isNotNull);
  });

  test("an item deleted in the app is ticked in Cookidoo once", () async {
    await cookidoo.sync();
    await cookidoo.itemsDeleted(await list.delete(await stored()));
    await cookidoo.sync();
    expect(remote.synced.last, [("i1", true)]);
    await cookidoo.sync();
    expect(remote.synced.last, isEmpty);
    expect(await stored(), isEmpty);
    expect((await SharedPreferences.getInstance()).getString(CookidooConfig.removedKey), "{}");
  });

  test("coming back to the app syncs, but not right after a sync", () async {
    await cookidoo.syncOnResume();
    await cookidoo.syncOnResume();
    expect(remote.synced, hasLength(1));
  });
}
