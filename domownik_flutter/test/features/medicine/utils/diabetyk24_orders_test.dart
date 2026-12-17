import "package:domownik/features/medicine/utils/diabetyk24_orders.dart";
import "package:flutter_test/flutter_test.dart";

import "diabetyk24_fixtures.dart";

void main() {
  test("reads orders with their number, day, status and lines", () {
    final orders = parseDiabetyk24Orders(diabetyk24OrdersPage());

    expect(orders, hasLength(2), reason: "the order without a date is skipped");
    final first = orders.first;
    expect(first.number, "1000000002");
    expect(first.placedOn, DateTime(2026, 12, 14));
    expect(first.status, "W realizacji");
    expect(first.items.map((item) => item.slug), [
      "refundacja-nfz-sensor-cgm-test-1-szt",
      "zestaw-infuzyjny-test-refundacja",
    ]);
    expect(first.items.first.name, "Sensor CGM Test 1 szt. - do pompy");
    expect(first.items.map((item) => item.units), [5, 10], reason: "the pack size in the name is not the count");
    expect(orders.last.placedOn, DateTime(2026, 11, 2));
  });

  test("a page without orders gives none", () {
    expect(parseDiabetyk24Orders("<html><body><p>Brak zamówień</p></body></html>"), isEmpty);
  });

  test("the JSON cache round-trips and drops malformed entries", () {
    final orders = parseDiabetyk24Orders(diabetyk24OrdersPage());
    final json = [
      ...diabetyk24OrdersToJson(orders),
      {"number": 1},
      "x",
    ];

    expect(diabetyk24OrdersToJson(diabetyk24OrdersFromJson(json)), diabetyk24OrdersToJson(orders));
    expect(diabetyk24OrdersFromJson(null), isEmpty);
  });
}
