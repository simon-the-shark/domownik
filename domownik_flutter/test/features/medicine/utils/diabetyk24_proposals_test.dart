import "package:clock/clock.dart";
import "package:domownik/features/medicine/models/diabetyk24_order.dart";
import "package:domownik/features/medicine/utils/diabetyk24_proposals.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

final _sensors = Medicine(
  id: UuidValue.fromString("0193d6a0-0000-7000-8000-000000000001"),
  name: "Sensory Simplera",
  kind: MedicineKind.diabetes,
  createdAt: DateTime.utc(2026),
);
final _sets = Medicine(
  id: UuidValue.fromString("0193d6a0-0000-7000-8000-000000000002"),
  name: "Zestawy infuzyjne",
  kind: MedicineKind.diabetes,
  createdAt: DateTime.utc(2026),
);
final _reservoirs = Medicine(
  id: UuidValue.fromString("0193d6a0-0000-7000-8000-000000000003"),
  name: "Zbiorniki",
  kind: MedicineKind.diabetes,
  createdAt: DateTime.utc(2026),
);

Diabetyk24Order _order(String number, DateTime day, List<Diabetyk24Item> items, {String status = "Zrealizowane"}) =>
    (number: number, placedOn: day, status: status, items: items);

const Diabetyk24Item _sensor = (name: "Sensor CGM Simplera Sync 1 szt.", slug: "sensor-simplera", units: 5);
const Diabetyk24Item _set = (name: "Zestaw infuzyjny Quick-set", slug: "zestaw-quick-set", units: 10);
const Diabetyk24Item _reservoir = (name: "Pojemnik na insulinę 3 ml", slug: "pojemnik-3ml", units: 10);

MedicinePurchase _purchase(Medicine medicine, String ref, {int coverageDays = 30}) => MedicinePurchase(
  medicineId: medicine.id!,
  purchasedOn: DateTime.utc(2026, 10),
  coverageDays: coverageDays,
  externalRef: ref,
);

List<Diabetyk24Proposal> _proposals(
  List<Diabetyk24Order> orders, {
  List<MedicinePurchase> purchases = const [],
  Set<String> dismissed = const {},
}) => withClock(
  Clock.fixed(DateTime(2026, 12, 16, 12)),
  () => diabetyk24Proposals(
    orders: orders,
    purchases: purchases.lock,
    supplies: [_sensors, _sets, _reservoirs],
    dismissed: dismissed.lock,
  ),
);

void main() {
  test("offers unrecorded lines, newest first, matched to supplies by name", () {
    final proposals = _proposals([
      _order("1", DateTime(2026, 11, 20), [_set]),
      _order("2", DateTime(2026, 12, 14), [_sensor]),
    ]);

    expect(proposals.map((p) => p.ref), ["diabetyk24:2:sensor-simplera", "diabetyk24:1:zestaw-quick-set"]);
    expect(proposals.first.medicine, _sensors);
    expect(proposals.last.medicine, _sets);
    expect(proposals.first.coverageDays, isNull);
  });

  test("skips recorded, dismissed, cancelled and old lines", () {
    final proposals = _proposals(
      [
        _order("1", DateTime(2026, 12, 10), [_sensor, _set]),
        _order("2", DateTime(2026, 12, 12), [_sensor], status: "Anulowane"),
        _order("3", DateTime(2026, 10, 2), [_set]),
        _order("4", DateTime(2026, 12, 15), [_reservoir]),
      ],
      purchases: [_purchase(_sensors, "diabetyk24:1:sensor-simplera")],
      dismissed: {"diabetyk24:1:zestaw-quick-set"},
    );

    expect(proposals.map((p) => p.ref), ["diabetyk24:4:pojemnik-3ml"]);
  });

  test("a product recorded before goes to the same supply with the same coverage", () {
    final proposals = _proposals(
      [
        _order("5", DateTime(2026, 12, 15), [_reservoir]),
      ],
      purchases: [_purchase(_reservoirs, "diabetyk24:4:pojemnik-3ml", coverageDays: 90)],
    );

    expect(proposals.single.medicine, _reservoirs, reason: "no shared words, but recorded as Zbiorniki before");
    expect(proposals.single.coverageDays, 90);
  });

  test("a supply of another kind never matches, the same kind counts without shared words", () {
    final minimedSensor = _sensors.copyWith(name: "Sensor MiniMed", wearDays: 7);
    final proposals = withClock(
      Clock.fixed(DateTime(2026, 12, 16, 12)),
      () => diabetyk24Proposals(
        orders: [
          _order("6", DateTime(2026, 12, 15), [
            (name: "Pojemnik na insulinę MiniMed", slug: "pojemnik-minimed", units: 10),
            (name: "Czujnik Simplera", slug: "czujnik", units: 5),
          ]),
        ],
        purchases: const IListConst([]),
        supplies: [minimedSensor],
        dismissed: const ISetConst({}),
      ),
    );

    final reservoir = proposals.firstWhere((p) => p.item.slug == "pojemnik-minimed");
    final sensor = proposals.firstWhere((p) => p.item.slug == "czujnik");
    expect(reservoir.medicine, isNull, reason: "a reservoir is not a sensor, despite MiniMed");
    expect(sensor.medicine, minimedSensor);
    expect(sensor.coverageDays, 35, reason: "5 sensors of 7 days");
  });

  test("a product on two lines of one order is one purchase with all its pieces", () {
    final proposal = _proposals([
      _order("1", DateTime(2026, 12, 10), [_sensor, (name: _sensor.name, slug: _sensor.slug, units: 2), _set]),
    ]).singleWhere((proposal) => proposal.item.slug == _sensor.slug);
    expect(proposal.item.units, 7);
  });

  test("patches for a sensor are not offered as that sensor", () {
    final proposal = _proposals([
      _order("1", DateTime(2026, 12, 10), [
        (name: "Plastry ochronne na sensory Simplera - 10 szt.", slug: "plastry", units: 3),
      ]),
    ]).single;
    expect(proposal.medicine, isNull);
  });
}
