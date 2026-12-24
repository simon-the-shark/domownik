import "package:clock/clock.dart";
import "package:domownik/config/diabetyk24_config.dart";
import "package:domownik/core/diabetyk24_api.dart";
import "package:domownik/core/diabetyk24_session_store.dart";
import "package:domownik/features/medicine/api/diabetyk24_repository.dart";
import "package:domownik/features/medicine/api/medicine_repository.dart";
import "package:domownik/features/medicine/models/diabetyk24_status.dart";
import "package:domownik/features/medicine/utils/diabetyk24_proposals.dart";
import "package:domownik/features/medicine/utils/diabetyk24_setup.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/utils/medicine_stock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart" show AuthSuccess;
import "package:shared_preferences/shared_preferences.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../utils/diabetyk24_fixtures.dart";

const Diabetyk24Session _session = (userAgent: "TestBrowser/1.0", cookies: {"PHPSESSID": "abc"});

const _first = "/account/orders-history";
const _second = "/account/orders-history?page=2";
const _third = "/account/orders-history?page=3";

/// The shop: answers each address with its page, and like it refuses the ones it has no answer for.
class _FakeShop extends Diabetyk24Api {
  _FakeShop(this.pages);

  final Map<String, String> pages;
  final List<String> asked = [];

  /// Runs before each answer: what the person does while the shop is thinking.
  Future<void> Function()? meanwhile;

  @override
  Future<({String html, Diabetyk24Session session})> ordersPage(
    Diabetyk24Session session, {
    String path = Diabetyk24Config.ordersPath,
  }) async {
    asked.add(path);
    await meanwhile?.call();
    final html = pages[path];
    if (html == null) throw const Diabetyk24Exception(0, "refused");
    return (html: html, session: session);
  }
}

class _FakeSessionStore extends Diabetyk24SessionStore {
  _FakeSessionStore(this.session);

  Diabetyk24Session? session;
  String? owner;
  var webCookiesCleared = false;

  @override
  Future<Diabetyk24Session?> read() async => session;

  @override
  Future<void> write(Diabetyk24Session session) async => this.session = session;

  @override
  Future<String?> readOwner() async => owner;

  @override
  Future<void> writeOwner(String userId) async => owner = userId;

  @override
  Future<void> clear() async {
    session = null;
    owner = null;
  }

  /// The WebView and its cookies exist only on a phone.
  @override
  Future<void> clearWebCookies() async => webCookiesCleared = true;
}

class _SwitchingAuth extends FakeAuth {
  _SwitchingAuth(super.userId);

  void signInAs(UuidValue userId) =>
      state = AuthSuccess(authStrategy: "jwt", token: "test", authUserId: userId, scopeNames: const {});
}

Map<String, String> _year() => {
  _first: diabetyk24HistoryPage(
    [
      (number: "30", day: "3.12.2026", product: "Sensor CGM Simplera Sync"),
      (number: "29", day: "1.10.2026", product: "Pojemnik na insulinę 3 ml"),
    ],
    pages: [2, 3],
  ),
  _second: diabetyk24HistoryPage(
    [
      (number: "20", day: "5.05.2026", product: "Zestaw infuzyjny Quick-set"),
      (number: "19", day: "2.04.2026", product: "Sensor CGM Simplera Sync"),
    ],
    pages: [1, 3],
  ),
  _third: diabetyk24HistoryPage(
    [
      (number: "10", day: "10.01.2026", product: "Paski testowe Contour Plus"),
      (number: "9", day: "10.10.2025", product: "Sensor Dexcom G7"),
    ],
    pages: [1, 2],
  ),
};

void main() {
  late DateTime now;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 18, 12);
  });

  /// The whole test runs on [now], the database included (it refuses a clock that goes back).
  void shopTest(String description, Future<void> Function() body) =>
      test(description, () => withClock(Clock(() => now), body));

  Future<(ProviderContainer, FakeHousehold)> connected(_FakeShop shop, {bool withHousehold = true}) async {
    final fake = await FakeHousehold.create(withHousehold: withHousehold);
    final container = createContainer(
      overrides: [
        ...fake.overrides,
        diabetyk24ApiProvider.overrideWithValue(shop),
        diabetyk24SessionStoreProvider.overrideWithValue(_FakeSessionStore(_session)),
      ],
    )..listen(medicineRepositoryProvider, (_, _) {});
    return (container, fake);
  }

  Future<Diabetyk24Status> check(ProviderContainer container, {bool force = false}) async {
    await container.read(diabetyk24Provider.notifier).refresh(force: force);
    return container.read(diabetyk24Provider.future);
  }

  shopTest("the first check reads the year and adds its supplies with nothing in stock", () async {
    final shop = _FakeShop(_year());
    final (container, fake) = await connected(shop);

    final status = await check(container);

    expect(shop.asked, [_first, _second, _third]);
    expect(status.problem, isNull);
    expect(status.orders.map((order) => order.number), ["30", "29", "20", "19", "10"]);
    final rows = await Medicine.db.find(fake.session);
    expect(
      {for (final row in rows) row.name: (row.stock, row.wearDays)},
      {
        "Sensor CGM Simplera Sync": (0, 7),
        "Pojemnik na insulinę 3 ml": (0, 3),
        "Zestaw infuzyjny Quick-set": (0, 3),
        "Paski testowe Contour Plus": (0, null),
      },
    );
    expect(status.added, unorderedEquals(rows.map((row) => row.name)));
    for (final row in rows) {
      expect((row.kind, row.memberId, row.nextPurchaseOn), (MedicineKind.diabetes, fake.me.id, null));
    }
    expect(await MedicinePurchase.db.count(fake.session), 0);
  });

  shopTest("the recent order is offered as a purchase of the added supply and fills its stock", () async {
    final (container, fake) = await connected(_FakeShop(_year()));
    final status = await check(container);

    final rows = await Medicine.db.find(fake.session);

    final proposal = diabetyk24Proposals(
      orders: status.orders.unlock,
      purchases: const IListConst([]),
      supplies: rows,
      dismissed: status.dismissed,
    ).single;
    expect((proposal.order.number, proposal.medicine?.name), ("30", "Sensor CGM Simplera Sync"));

    await container.read(medicineRepositoryProvider.notifier).recordPurchases([
      (medicineId: proposal.medicine!.id!, purchase: importedPurchase(proposal, wearDays: proposal.medicine!.wearDays)),
    ]);
    final sensor = (await withCurrentStock(fake.session, [
      (await Medicine.db.findById(fake.session, proposal.medicine!.id!))!,
    ])).single;
    expect((sensor.stock, sensor.nextPurchaseOn), (5, DateTime.utc(2027, 1, 7)));
  });

  shopTest("a later check reads only the new orders and adds only what is new", () async {
    final shop = _FakeShop(_year());
    final (container, fake) = await connected(shop);
    await check(container);
    shop.asked.clear();

    // The same day: nothing is asked unless the person asks.
    now = DateTime(2026, 12, 18, 20);
    await check(container);
    expect(shop.asked, isEmpty);

    shop.pages[_first] = diabetyk24HistoryPage(
      [
        (number: "31", day: "19.12.2026", product: "Lancety Microlet"),
        (number: "30", day: "3.12.2026", product: "Sensor CGM Simplera Sync"),
      ],
      pages: [2, 3],
    );
    now = DateTime(2026, 12, 20, 12);
    final status = await check(container);

    expect(shop.asked, [_first], reason: "order 30 is known, so the older pages are too");
    expect(status.added, ["Lancety Microlet"]);
    expect(status.orders, hasLength(6));
    expect(await Medicine.db.count(fake.session), 5);
  });

  shopTest("a supply the person removed does not come back", () async {
    final (container, fake) = await connected(_FakeShop(_year()));
    await check(container);
    final strips = (await Medicine.db.find(fake.session)).singleWhere((row) => row.name.startsWith("Paski"));
    await container.read(medicineRepositoryProvider.notifier).delete(strips);

    final status = await check(container, force: true);

    expect(status.added, isEmpty);
    expect((await Medicine.db.find(fake.session)).map((row) => row.name), isNot(contains(strips.name)));
  });

  shopTest("what the cabinet has already is not added again", () async {
    final (container, fake) = await connected(_FakeShop(_year()));
    await Medicine.db.insertRow(
      fake.session,
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 4, createdAt: DateTime.utc(2026)),
    );

    final status = await check(container);

    expect(status.added, isNot(contains("Sensor CGM Simplera Sync")));
    final sensors = (await Medicine.db.find(fake.session)).where((row) => row.name.startsWith("Sensor"));
    expect(sensors.single.stock, 4);
  });

  shopTest("a failed further page keeps what was read; the next check goes back for the rest", () async {
    final shop = _FakeShop(_year());
    final third = shop.pages.remove(_third)!;
    final (container, fake) = await connected(shop);

    final status = await check(container);
    expect(status.problem, isNull);
    expect(status.orders, hasLength(4));
    expect(await Medicine.db.count(fake.session), 3);

    shop
      ..pages[_third] = third
      ..asked.clear();
    now = DateTime(2026, 12, 19, 13);
    final next = await check(container);
    expect(shop.asked, [_first, _second, _third]);
    expect(next.added, ["Paski testowe Contour Plus"]);
  });

  shopTest("a phone connected before the app read the whole year reads it at once", () async {
    SharedPreferences.setMockInitialValues({
      Diabetyk24Config.checkedAtKey: DateTime(2026, 12, 18, 11).toIso8601String(),
    });
    final shop = _FakeShop(_year());
    final (container, _) = await connected(shop);

    final status = await check(container);

    expect(shop.asked, hasLength(3));
    expect(status.added, hasLength(4));
  });

  shopTest("the shop refusing the first page is a problem and changes nothing", () async {
    final (container, fake) = await connected(_FakeShop({}));

    final status = await check(container);

    expect(status.problem, Diabetyk24Problem.unreachable);
    expect(status.checkedAt, isNull);
    expect(await Medicine.db.count(fake.session), 0);
  });

  shopTest("a line skipped during a check stays skipped", () async {
    final shop = _FakeShop(_year());
    final (container, _) = await connected(shop);
    shop.meanwhile = () => container.read(diabetyk24Provider.notifier).dismiss(["d24:30:sensor"]);

    final status = await check(container);

    expect(status.dismissed, {"d24:30:sensor"});
    expect(status.orders, isNotEmpty);
  });

  shopTest("disconnecting during a check forgets the session for good", () async {
    final shop = _FakeShop(_year());
    final (container, fake) = await connected(shop);
    shop.meanwhile = () async {
      shop.meanwhile = null;
      await container.read(diabetyk24Provider.notifier).disconnect();
    };

    final status = await check(container);

    expect(shop.asked, [_first]);
    expect(status.connected, isFalse);
    expect(status.orders, isEmpty);
    expect(await container.read(diabetyk24SessionStoreProvider).read(), isNull);
    expect((await SharedPreferences.getInstance()).getString(Diabetyk24Config.ordersKey), isNull);
    expect(await Medicine.db.count(fake.session), 0);
  });

  shopTest("without a household nothing is added yet; with one, the next check adds them", () async {
    final (container, fake) = await connected(_FakeShop(_year()), withHousehold: false);

    final status = await check(container);
    expect(status.orders, hasLength(5));
    expect(status.added, isEmpty);
    expect(await Medicine.db.count(fake.session), 0);

    await Household.db.insertRow(fake.session, Household(name: "Dom", createdAt: DateTime.utc(2026), ratioA: 5000));
    final next = await check(container, force: true);
    expect(next.added, hasLength(4));
  });

  shopTest("skipped lines come back, and skipping keeps orders that came meanwhile", () async {
    final (container, _) = await connected(_FakeShop(_year()));
    final notifier = container.read(diabetyk24Provider.notifier);
    await Future.wait([
      notifier.dismiss(["a", "b"]),
      notifier.refresh(),
    ]);
    var status = await container.read(diabetyk24Provider.future);
    expect(status.dismissed, {"a", "b"});
    expect(status.orders, hasLength(5));

    await notifier.undismiss(["a"]);
    status = await container.read(diabetyk24Provider.future);
    expect(status.dismissed, {"b"});
    expect((await SharedPreferences.getInstance()).getStringList(Diabetyk24Config.dismissedKey), ["b"]);
  });

  shopTest("a connection from before the app remembered whose it is goes to the person signed in", () async {
    final (container, fake) = await connected(_FakeShop(_year()));
    final status = await check(container);
    expect(status.connected, isTrue);
    expect(await container.read(diabetyk24SessionStoreProvider).readOwner(), fake.userId.uuid);
  });

  shopTest("someone else signing in on this phone starts without the first person's orders", () async {
    final shop = _FakeShop(_year());
    final store = _FakeSessionStore(_session)..owner = "somebody-else";
    SharedPreferences.setMockInitialValues({
      Diabetyk24Config.ordersKey: "[]",
      Diabetyk24Config.checkedAtKey: DateTime(2026, 12, 18, 11).toIso8601String(),
      Diabetyk24Config.addedKey: ["sensor simplera"],
      Diabetyk24Config.dismissedKey: ["diabetyk24:1:sensor"],
    });
    final fake = await FakeHousehold.create();
    final container = createContainer(
      overrides: [
        ...fake.overrides,
        diabetyk24ApiProvider.overrideWithValue(shop),
        diabetyk24SessionStoreProvider.overrideWithValue(store),
      ],
    );

    final status = await check(container, force: true);

    expect(status, const Diabetyk24Status());
    expect(shop.asked, isEmpty);
    expect((store.session, store.owner, store.webCookiesCleared), (null, null, true));
    expect((await SharedPreferences.getInstance()).getKeys().where((key) => key.startsWith("diabetyk24")), isEmpty);

    // The account they connect then is theirs.
    await container.read(diabetyk24Provider.notifier).connect(_session);
    expect(store.owner, fake.userId.uuid);
    expect((await container.read(diabetyk24Provider.future)).orders, isNotEmpty);
  });

  shopTest("somebody signing in during a check gets nothing of it", () async {
    final shop = _FakeShop(_year());
    final store = _FakeSessionStore(_session);
    final fake = await FakeHousehold.create();
    final container = createContainer(
      overrides: [
        authProvider.overrideWith(() => _SwitchingAuth(fake.userId)),
        ...fake.overrides.skip(1),
        diabetyk24ApiProvider.overrideWithValue(shop),
        diabetyk24SessionStoreProvider.overrideWithValue(store),
      ],
    )..listen(diabetyk24Provider, (_, _) {});
    shop.meanwhile = () async {
      shop.meanwhile = null;
      (container.read(authProvider.notifier) as _SwitchingAuth).signInAs(
        UuidValue.fromString("01900000-0000-7000-8000-000000000002"),
      );
      await container.read(diabetyk24Provider.future);
    };

    final status = await check(container);

    expect(shop.asked, [_first]);
    expect(status, const Diabetyk24Status());
    expect(store.session, isNull);
    expect((await SharedPreferences.getInstance()).getString(Diabetyk24Config.ordersKey), isNull);
    expect(await Medicine.db.count(fake.session), 0);
  });
}
