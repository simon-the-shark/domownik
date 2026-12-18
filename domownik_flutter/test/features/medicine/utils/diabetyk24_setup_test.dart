import "package:clock/clock.dart";
import "package:domownik/features/medicine/models/diabetyk24_order.dart";
import "package:domownik/features/medicine/utils/diabetyk24_proposals.dart";
import "package:domownik/features/medicine/utils/diabetyk24_setup.dart";
import "package:domownik/features/medicine/utils/supply_guess.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

const Diabetyk24Item _sensor = (
  name: "Sensor CGM Simplera™ Sync 1 szt. - do pompy MiniMed 780G (MMT-5120D2)",
  slug: "sensor-simplera",
  units: 5,
);
const Diabetyk24Item _reservoir = (
  name: "Pojemnik na insulinę 3 ml do pomp Medtronic MiniMed™ (MMT-332A)",
  slug: "pojemnik",
  units: 10,
);
const Diabetyk24Item _glucose = (name: "Glukoza w tabletkach", slug: "glukoza", units: 1);

List<SupplyDraft> _drafts(List<Diabetyk24Order> orders, {List<Medicine> supplies = const []}) => withClock(
  Clock.fixed(DateTime(2026, 12, 18, 12)),
  () => diabetyk24SupplyDrafts(
    diabetyk24Proposals(
      orders: orders,
      purchases: const IListConst([]),
      supplies: supplies,
      dismissed: const ISetConst({}),
    ),
  ),
);

void main() {
  test("works out new supplies from the orders: name, wear time, pieces left, next purchase", () {
    final drafts = _drafts([
      (
        number: "2002588152",
        placedOn: DateTime(2026, 12, 3),
        status: "Zrealizowane",
        items: [_glucose, _sensor, _reservoir],
      ),
    ]);

    expect(drafts.map((d) => d.setup.name), [
      "Sensor CGM Simplera Sync",
      "Pojemnik na insulinę 3 ml",
      "Glukoza w tabletkach",
    ]);
    final sensor = drafts.first;
    expect(sensor.type, SupplyType.sensor);
    expect(sensor.setup.wearDays, 7);
    expect(sensor.setup.stock, 3, reason: "5 bought on 3 December, two worn in the 15 days since");
    expect(sensor.setup.nextPurchaseOn, DateTime(2027, 1, 7), reason: "5 sensors of 7 days");
    expect(sensor.setup.purchases.single, (
      externalRef: "diabetyk24:2002588152:sensor-simplera",
      purchasedOn: DateTime(2026, 12, 3),
      units: 5,
      coverageDays: 35,
    ));
    expect(drafts[1].setup.stock, 5, reason: "10 reservoirs, five used up at one per 3 days");
    expect(drafts.last.type, isNull, reason: "glucose tablets are left unticked");
  });

  test("the same product from two orders is one supply with both purchases", () {
    final drafts = _drafts([
      (number: "2", placedOn: DateTime(2026, 12, 10), status: "W realizacji", items: [_sensor]),
      (number: "1", placedOn: DateTime(2026, 11, 12), status: "Zrealizowane", items: [_sensor]),
    ]);

    final sensor = drafts.single;
    expect(sensor.setup.purchases.map((p) => p.externalRef), [
      "diabetyk24:2:sensor-simplera",
      "diabetyk24:1:sensor-simplera",
    ]);
    expect(sensor.setup.stock, 5, reason: "10 bought since 12 November, five worn in the 36 days since");
    expect(sensor.setup.nextPurchaseOn, DateTime(2027, 1, 14));
  });

  test("lines of a supply the cabinet has are not drafts", () {
    final drafts = _drafts(
      [
        (number: "1", placedOn: DateTime(2026, 12, 3), status: "Zrealizowane", items: [_sensor, _reservoir]),
      ],
      supplies: [
        Medicine(
          id: UuidValue.fromString("0193d6a0-0000-7000-8000-000000000001"),
          name: "Sensory",
          kind: MedicineKind.diabetes,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );

    expect(drafts.map((d) => d.setup.name), ["Pojemnik na insulinę 3 ml"]);
  });
}
