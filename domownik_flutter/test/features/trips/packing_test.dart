import "package:clock/clock.dart";
import "package:domownik/features/trips/utils/packing.dart";
import "package:domownik/features/trips/utils/trip_labels.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

final _me = UuidValue.fromString("0190a0a0-0000-7000-8000-000000000001");
final _partner = UuidValue.fromString("0190a0a0-0000-7000-8000-000000000002");
final _now = DateTime(2026, 12, 10, 12);

Trip _trip({double? min, double? max, int rain = 0, int snow = 0, String? tags, bool laundry = false}) => Trip(
  title: "Zakopane",
  startsOn: DateTime.utc(2026, 12, 20),
  endsOn: DateTime.utc(2026, 12, 28),
  tags: tags,
  laundry: laundry,
  minTemp: min,
  maxTemp: max,
  rainDays: min == null ? null : rain,
  snowDays: min == null ? null : snow,
  createdAt: _now,
);

List<PackingLine> _list(
  Trip trip, {
  DateTime? end,
  List<PackingRule> rules = const [],
  List<Medicine> medicines = const [],
  List<MedicineUsage> usages = const [],
  List<MedicinePurchase> purchases = const [],
  List<TripItem> items = const [],
  double reserve = 2,
}) => withClock(
  Clock.fixed(_now),
  () => workOutPackingList((
    trip: trip,
    start: DateTime(2026, 12, 20),
    end: end ?? DateTime(2026, 12, 28),
    memberId: _me,
    supplyReserve: reserve,
    rules: rules.toIList(),
    medicines: medicines.toIList(),
    usages: usages.toIList(),
    purchases: purchases.toIList(),
    items: items.toIList(),
  ), (key) => key),
);

int? _quantity(List<PackingLine> lines, String key) => lines.where((line) => line.key == key).firstOrNull?.quantity;

void main() {
  test("counts clothes from the days and the weather", () {
    final lines = _list(_trip(min: -1, max: 6, rain: 2));
    expect(_quantity(lines, "rule:underwear"), 10); // 9 days + 1 spare
    expect(_quantity(lines, "rule:trousers"), 3); // 1 for every 3 days
    expect(_quantity(lines, "rule:rainJacket"), 1);
    expect(_quantity(lines, "rule:hatGloves"), 1);
    expect(_quantity(lines, "rule:swimsuit"), isNull);
    expect(_quantity(lines, "rule:sunscreen"), isNull);
  });

  test("leaves weather rules out until the weather is known", () {
    final lines = _list(_trip());
    expect(_quantity(lines, "rule:underwear"), 10);
    expect(_quantity(lines, "rule:jacket"), isNull);
    expect(_quantity(lines, "rule:sunglasses"), isNull);
  });

  test("laundry caps clothes at a week", () {
    final lines = _list(_trip(min: 10, max: 20, laundry: true));
    expect(_quantity(lines, "rule:underwear"), 8);
    expect(_quantity(lines, "rule:toothbrush"), 1);
  });

  test("tags switch rules on", () {
    expect(_quantity(_list(_trip(min: 0, max: 5)), "rule:passport"), isNull);
    expect(_quantity(_list(_trip(min: 0, max: 5, tags: "Za granicą")), "rule:passport"), 1);
  });

  test("a negative tag switches a rule off", () {
    final rule = PackingRule(
      name: "Parasol",
      category: PackingCategory.gear,
      amount: 1,
      notTag: "Auto",
      memberId: _me,
      updatedAt: _now,
    );
    final key = "rule:${rule.id}";
    expect(_quantity(_list(_trip(), rules: [rule]), key), 1);
    expect(_quantity(_list(_trip(tags: "góry\nauto"), rules: [rule]), key), isNull);
  });

  test("diabetes rules show only with diabetes supplies", () {
    final sensor = Medicine(
      id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000a1"),
      name: "Sensor",
      kind: MedicineKind.diabetes,
      memberId: _me,
      wearDays: 14,
      inUseSince: DateTime.utc(2026, 12, 10),
      stock: 1,
      earliestPurchaseOn: DateTime.utc(2026, 12, 15),
      createdAt: _now,
    );
    expect(_quantity(_list(_trip()), "rule:glucose"), isNull);
    final lines = _list(_trip(), medicines: [sensor]);
    expect(_quantity(lines, "rule:glucose"), 1);
    // Put on 10 Dec, changed on 24 Dec: one change during the trip, twice for the reserve.
    final line = lines.singleWhere((line) => line.key == "supply:${sensor.id}");
    expect(line.quantity, 2);
    expect((line.reason as SupplyReason).source, SupplySource.changes);
    expect(line.check!.short, isTrue);
    expect(line.check!.buyFrom, DateTime(2026, 12, 15));
  });

  test("the partner's supplies stay off my list", () {
    final pens = Medicine(name: "Igły", kind: MedicineKind.diabetes, memberId: _partner, createdAt: _now);
    expect(_list(_trip(), medicines: [pens]).where((line) => line.key.startsWith("supply:")), isEmpty);
  });

  test("works out the pace from the usage history", () {
    final strips = Medicine(
      id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000a2"),
      name: "Paski",
      kind: MedicineKind.diabetes,
      createdAt: _now,
    );
    // 4 boxes in the last 40 days: 0.1 a day, 0.9 for 9 days, 1.8 with the reserve.
    final usages = [
      for (final day in [40, 30, 20, 10])
        MedicineUsage(medicineId: strips.id!, usedOn: DateTime.utc(2026, 12, 10 - day)),
    ];
    final line = _list(_trip(), medicines: [strips], usages: usages).singleWhere((line) => line.name == "Paski");
    expect((line.reason as SupplyReason).source, SupplySource.history);
    expect(line.quantity, 2);
    expect(line.check!.short, isFalse);
  });

  test("falls back to purchases, then to one unit", () {
    final insulin = Medicine(
      id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000a3"),
      name: "Insulina",
      kind: MedicineKind.diabetes,
      createdAt: _now,
    );
    final purchase = MedicinePurchase(
      medicineId: insulin.id!,
      purchasedOn: DateTime.utc(2026, 11),
      coverageDays: 90,
      units: 10,
    );
    final bought = _list(_trip(), medicines: [insulin], purchases: [purchase]).singleWhere((l) => l.name == "Insulina");
    expect((bought.reason as SupplyReason).source, SupplySource.purchases);
    expect(bought.quantity, 2); // 10 / 90 × 9 = 1, × 2 = 2
    final unknown = _list(_trip(), medicines: [insulin]).singleWhere((l) => l.name == "Insulina");
    expect(unknown.quantity, 1);
  });

  test("my changes win over the worked-out line", () {
    final trip = _trip(min: 5, max: 10);
    final items = [
      TripItem(tripId: _me, memberId: _me, lineKey: "rule:socks", quantity: 6, packed: true, updatedAt: _now),
      TripItem(tripId: _me, memberId: _partner, lineKey: "rule:pajamas", skipped: true, updatedAt: _now),
      TripItem(tripId: _me, memberId: _me, name: "Kindle", category: PackingCategory.electronics, updatedAt: _now),
    ];
    final lines = _list(trip, items: items);
    final socks = lines.singleWhere((line) => line.key == "rule:socks");
    expect(socks.quantity, 6);
    expect(socks.computed, 10);
    expect(socks.packed, isTrue);
    expect(lines.singleWhere((line) => line.key == "rule:pajamas").skipped, isFalse);
    expect(lines.where((line) => line.name == "Kindle"), hasLength(1));
    expect(packingProgress(lines).packed, 1);
  });

  test("what is left to pack hides packed and left-out lines", () {
    final items = [
      TripItem(tripId: _me, memberId: _me, lineKey: "rule:socks", packed: true, updatedAt: _now),
      TripItem(tripId: _me, memberId: _me, lineKey: "rule:pajamas", skipped: true, updatedAt: _now),
    ];
    final lines = _list(_trip(min: 5, max: 10), items: items);
    final left = leftToPack(lines);
    expect(left.map((line) => line.key), isNot(contains("rule:socks")));
    expect(left.map((line) => line.key), isNot(contains("rule:pajamas")));
    expect(left, hasLength(lines.length - 2));
  });

  test("a learned quantity becomes my rule and keeps the pace", () {
    final trip = _trip(min: 5, max: 10);
    final underwear = _list(trip).singleWhere((line) => line.key == "rule:underwear");
    final learned = learnedQuantity(underwear.rule!, underwear, 8, _me, _now);
    expect(learned.memberId, _me);
    expect(learned.builtInKey, "underwear");
    expect(learned.extra, -1);
    final next = _list(
      trip,
      end: DateTime(2026, 12, 23),
      rules: [learned.copyWith(id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000b1"))],
    );
    expect(_quantity(next, "rule:underwear"), 3); // 4 days − 1
    final skipped = learnedSkip(underwear.rule!, _me, _now);
    expect(_quantity(_list(trip, rules: [skipped]), "rule:underwear"), isNull);
    // The partner's change does not touch my list.
    expect(_quantity(_list(trip, rules: [skipped.copyWith(memberId: _partner)]), "rule:underwear"), 10);
  });

  Medicine medicine(int n, {UuidValue? member, MedicineKind kind = MedicineKind.medicine, DateTime? expiresOn}) =>
      Medicine(
        id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000c$n"),
        name: "Lek $n",
        strength: "500 mg",
        kind: kind,
        memberId: member,
        expiresOn: expiresOn,
        createdAt: _now,
      );

  test("medicines to pick: mine and the shared ones, without diabetes supplies", () {
    final (:own, :shared) = pickableMedicines([
      medicine(1, member: _me),
      medicine(2),
      medicine(3, member: _partner),
      medicine(4, member: _me, kind: MedicineKind.diabetes),
    ], _me);
    expect(own.map((medicine) => medicine.name), ["Lek 1"]);
    expect(shared.map((medicine) => medicine.name), ["Lek 2"]);
  });

  test("only picked medicines are on the list, with the expiry date when it passes during the trip", () {
    TripItem pick(int n) => TripItem(
      tripId: _me,
      memberId: _me,
      lineKey: medicineLineKey(medicine(n).id!),
      name: "Lek $n 500 mg",
      category: PackingCategory.health,
      updatedAt: _now,
    );
    final lines = _list(
      _trip(),
      medicines: [
        medicine(1, expiresOn: DateTime.utc(2026, 12, 24)),
        medicine(2, expiresOn: DateTime.utc(2026, 12, 28)),
        medicine(3),
      ],
      // Medicine 4 was picked and then deleted from the cabinet.
      items: [pick(1), pick(2), pick(4)],
    ).where((line) => line.reason is MedicineReason).toList();
    expect(lines.map((line) => line.name), ["Lek 1 500 mg", "Lek 2 500 mg", "Lek 4 500 mg"]);
    expect(lines.map((line) => (line.reason as MedicineReason).expiresOn), [DateTime(2026, 12, 24), null, null]);
    expect(lines.every((line) => line.category == PackingCategory.health && line.quantity == 1), isTrue);
  });

  test("tag choices: the usual ones, my and shared rule tags, then the trip's own, each once", () {
    PackingRule rule(String tag, UuidValue? member) =>
        PackingRule(name: "x", category: PackingCategory.other, amount: 1, tag: tag, memberId: member, updatedAt: _now);
    final choices = tagChoices(
      [rule("Narty", _me), rule("góry", null), rule("rower", _partner), rule("Narty", null)],
      _me,
      ["kajak", "NARTY"],
    );
    expect(choices.sublist(choices.length - 2), ["Narty", "kajak"]);
    expect(choices.where((tag) => tag.toLowerCase() == "góry"), hasLength(1));
    expect(choices, isNot(contains("rower")));
  });

  group("the supply warning", () {
    Medicine sensor({int stock = 3, DateTime? next, DateTime? expires}) => Medicine(
      id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000a1"),
      name: "Sensor",
      kind: MedicineKind.diabetes,
      memberId: _me,
      wearDays: 7,
      // Changed on 17 Dec, before the trip of 20-28 Dec, and on 24 Dec, during it.
      inUseSince: DateTime.utc(2026, 12, 10),
      stock: stock,
      nextPurchaseOn: next,
      expiresOn: expires,
      createdAt: _now,
    );
    PackingLine line(Medicine medicine, {int? typed}) => _list(
      _trip(),
      medicines: [medicine],
      items: [
        if (typed != null)
          TripItem(
            tripId: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000f1"),
            memberId: _me,
            lineKey: "supply:${medicine.id}",
            quantity: typed,
            updatedAt: _now,
          ),
      ],
    ).singleWhere((line) => line.key == "supply:${medicine.id}");

    test("counts what is left on the first day", () {
      expect(lineWarning(line(sensor())), isNull);
      expect(lineWarning(line(sensor(stock: 2))), t.trips.warnings.shortByThen(left: 1, need: 2));
      expect(lineWarning(line(sensor(stock: 1))), t.trips.warnings.shortByThen(left: 0, need: 2));
    });

    test("leaves out the changes before when a purchase is due by then", () {
      expect(lineWarning(line(sensor(stock: 2, next: DateTime.utc(2026, 12, 18)))), isNull);
      expect(
        lineWarning(line(sensor(stock: 1, next: DateTime.utc(2026, 12, 18)))),
        t.trips.warnings.short(stock: 1, need: 2),
      );
    });

    test("goes by the quantity typed by hand", () {
      expect(lineWarning(line(sensor(), typed: 9)), t.trips.warnings.shortByThen(left: 2, need: 9));
      expect(lineWarning(line(sensor(stock: 2), typed: 1)), isNull);
    });

    test("names a batch that expires before the end", () {
      withClock(
        Clock.fixed(_now),
        () => expect(
          lineWarning(line(sensor(expires: DateTime.utc(2026, 12, 22)))),
          t.trips.warnings.expiresBatch(day: "22 grudnia"),
        ),
      );
    });
  });
}
