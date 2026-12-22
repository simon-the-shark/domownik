import "package:clock/clock.dart";
import "package:domownik/features/medicine/models/diabetyk24_order.dart";
import "package:domownik/features/medicine/utils/diabetyk24_history.dart";
import "package:domownik/features/medicine/utils/diabetyk24_orders.dart";
import "package:domownik/features/medicine/utils/diabetyk24_proposals.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

import "diabetyk24_fixtures.dart";

const _simplera = "Sensor CGM Simplera™ Sync 1 szt. - do pompy MiniMed 780G (MMT-5120D2)";

Medicine _supply(String name, {String id = "0193d6a0-0000-7000-8000-000000000001"}) =>
    Medicine(id: UuidValue.fromString(id), name: name, kind: MedicineKind.diabetes, createdAt: DateTime.utc(2026));

Diabetyk24Order _order(String number, DateTime day, List<String> products, {String status = "Zrealizowane"}) => (
  number: number,
  placedOn: day,
  status: status,
  items: [for (final name in products) (name: name, slug: "slug-${name.hashCode}", units: 5)],
);

T _on18December<T>(T Function() body) => withClock(Clock.fixed(DateTime(2026, 12, 18, 12)), body);

List<OrderedSupply> _missing(
  List<Diabetyk24Order> orders, {
  List<Medicine> supplies = const [],
  List<MedicinePurchase> purchases = const [],
  Set<String> added = const {},
}) => _on18December(() => missingSupplies(orders: orders, supplies: supplies, purchases: purchases, added: added.lock));

List<String> _names(List<OrderedSupply> supplies) => supplies.map((supply) => supply.name).toList();

void main() {
  group("missingSupplies", () {
    test("one per product of the last year, with its wear time", () {
      final missing = _missing([
        _order("1", DateTime(2026, 2), [_simplera, "Paski testowe Contour Plus"]),
        _order("2", DateTime(2026, 12), [_simplera, "Pojemnik na insulinę 3 ml do pomp Medtronic"]),
      ]);

      expect(missing.map((s) => (s.name, s.wearDays)), [
        ("Sensor CGM Simplera Sync", 7),
        ("Pojemnik na insulinę 3 ml", 3),
        ("Paski testowe Contour Plus", null),
      ]);
    });

    test("leaves out cancelled and old orders, and what is not a diabetes supply", () {
      expect(
        _missing([
          _order("1", DateTime(2026, 11), ["Sensor Libre 2"], status: "Anulowane"),
          _order("2", DateTime(2025, 12), ["Sensor Dexcom G7"]),
          _order("3", DateTime(2026, 11), ["Glukoza w tabletkach", "Etui na insulinę Frio"]),
        ]),
        isEmpty,
      );
    });

    test("an entry in the person's own words counts as the product", () {
      final orders = [
        _order("1", DateTime(2026, 12), [_simplera]),
      ];
      expect(_missing(orders, supplies: [_supply("Sensory")]), isEmpty);
      expect(_missing(orders, supplies: [_supply("Sensory Simplera")]), isEmpty);
      expect(_missing(orders, supplies: [_supply("Simplera")]), isEmpty);
      expect(_names(_missing(orders, supplies: [_supply("Sensory Guardian 4")])), ["Sensor CGM Simplera Sync"]);
      expect(_names(_missing(orders, supplies: [_supply("Zbiorniki")])), ["Sensor CGM Simplera Sync"]);
    });

    test("a product recorded as a purchase of a supply before is that supply, whatever its name", () {
      final order = _order("1", DateTime(2026, 12), [_simplera]);
      final supply = _supply("CGM do pompy Ani");
      expect(
        _missing(
          [order],
          supplies: [supply],
          purchases: [
            MedicinePurchase(
              medicineId: supply.id!,
              purchasedOn: DateTime.utc(2026, 10),
              coverageDays: 35,
              externalRef: diabetyk24Ref("0", order.items.single.slug),
            ),
          ],
        ),
        isEmpty,
      );
    });

    test("sizes are separate products, another wording of the same one is not", () {
      expect(
        _names(
          _missing([
            _order("1", DateTime(2026, 12), [
              "Pojemnik na insulinę 3 ml do pomp Medtronic MiniMed™",
              "Pojemnik na insulinę 1,8 ml do pomp Medtronic MiniMed™",
              "Zestaw infuzyjny MiniMed™ Quick-set™ do pomp Medtronic",
            ]),
            _order("2", DateTime(2026, 6), ["Zestaw infuzyjny Quick-set do pompy insulinowej"]),
          ]),
        ),
        ["Pojemnik na insulinę 3 ml", "Pojemnik na insulinę 1,8 ml", "Zestaw infuzyjny MiniMed Quick-set"],
      );
    });

    test("nothing more once they are added, and a removed one does not come back", () {
      final orders = [
        _order("1", DateTime(2026, 12), [_simplera, "Pojemnik na insulinę 3 ml do pomp Medtronic"]),
      ];
      final first = _missing(orders);
      expect(first, hasLength(2));

      expect(_missing(orders, supplies: [for (final supply in first) _supply(supply.name)]), isEmpty);
      expect(_missing(orders, added: {for (final supply in first) supply.key}), isEmpty);
    });
  });

  test("mergeOrders updates known orders, keeps the older ones and drops those over a year old", () {
    final merged = _on18December(
      () => mergeOrders(
        [
          _order("2", DateTime(2026, 11), const [], status: "W realizacji"),
          _order("1", DateTime(2026, 3), const []),
          _order("0", DateTime(2025, 11), const []),
        ],
        [_order("3", DateTime(2026, 12), const []), _order("2", DateTime(2026, 11), const [], status: "Anulowane")],
      ),
    );

    expect(merged.map((order) => (order.number, order.status)), [
      ("3", "Zrealizowane"),
      ("2", "Anulowane"),
      ("1", "Zrealizowane"),
    ]);
  });

  group("nextOrdersPath", () {
    final full = [for (var i = 0; i < 10; i++) (number: "$i", day: "1.12.2026", product: "Sensor Libre 2")];

    test("follows the pager until its last page", () {
      final page = diabetyk24HistoryPage(full, pages: [1, 2, 3]);
      expect(nextOrdersPath(page, number: 1), "/account/orders-history?page=2");
      expect(nextOrdersPath(page, number: 2), "/account/orders-history?page=3");
      expect(nextOrdersPath(page, number: 3), isNull);
    });

    test("reads relative and absolute links of this list, no others", () {
      expect(nextOrdersPath('<a href="?page=2">2</a>', number: 1), "/account/orders-history?page=2");
      expect(
        nextOrdersPath('<a href="https://diabetyk24.pl/account/orders-history?page=2">2</a>', number: 1),
        "/account/orders-history?page=2",
      );
      expect(nextOrdersPath('<a href="https://evil.test/account/orders-history?page=2">2</a>', number: 1), isNull);
      expect(nextOrdersPath('<a href="/sensory?page=2">2</a>', number: 1), isNull);
      expect(nextOrdersPath('<a href="mailto:sklep@example.com">e</a>', number: 1), isNull);
    });

    test("without a pager only a full page has a next one", () {
      expect(nextOrdersPath(diabetyk24HistoryPage(full), number: 1), "/account/orders-history?page=2");
      expect(nextOrdersPath(diabetyk24HistoryPage(full.sublist(1)), number: 1), isNull);
    });
  });
}
