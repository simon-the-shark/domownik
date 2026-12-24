import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../config/trips_config.dart";
import "../../../utils/dates.dart";
import "../../../utils/stable_sorted.dart";
import "built_in_rules.dart";

/// Why a line has its quantity, shown under it so every number can be checked.
sealed class PackingReason {
  const PackingReason();
}

/// From a rule: [amount] once, or for every [everyDays] of [days] (clothes capped by laundry), plus [extra].
class RuleReason extends PackingReason {
  const RuleReason({required this.amount, required this.everyDays, required this.days, required this.extra});

  final int amount;
  final int? everyDays;
  final int days;
  final int extra;
}

/// Where the pace of a diabetes supply comes from.
enum SupplySource {
  /// Units changed during the trip, from the wear time and when the one in use was put on.
  changes,

  /// The wear time of one unit, without a start day.
  wear,

  /// The "zużyte" taps of the last months.
  history,

  /// Units bought and how long a purchase lasts.
  purchases,

  /// Nothing to go by: one unit, to be set by hand.
  unknown,
}

/// From a diabetes supply: [need] units for the trip, times the [reserve].
class SupplyReason extends PackingReason {
  const SupplyReason({required this.source, required this.need, required this.reserve});

  final SupplySource source;
  final double need;
  final double reserve;
}

/// Picked from the medicine cabinet when the list was started.
class MedicineReason extends PackingReason {
  const MedicineReason({required this.expiresOn});

  /// The medicine's expiry date, when it passes before the trip is over.
  final DateTime? expiresOn;
}

/// Added by hand to this list.
class ManualReason extends PackingReason {
  const ManualReason();
}

/// What a diabetes supply's stock and papers say about the trip: `left` is what remains of the `stock` on its first
/// day, `expiresOn` the batch date when it passes before the trip is over.
typedef SupplyCheck = ({
  int? stock,
  int? left,
  bool short,
  DateTime? buyFrom,
  DateTime? prescriptionEndsOn,
  DateTime? expiresOn,
});

/// One line of a person's packing list.
class PackingLine {
  const PackingLine({
    required this.key,
    required this.name,
    required this.category,
    required this.computed,
    required this.reason,
    this.item,
    this.rule,
    this.check,
  });

  /// `rule:<key>`, `supply:<medicine id>`, `medicine:<medicine id>` for a picked medicine, or `item:<id>` for an item
  /// added by hand.
  final String key;
  final String name;
  final PackingCategory category;

  /// The worked-out quantity, before a change typed by hand.
  final int computed;
  final PackingReason reason;

  /// The stored change of this line (packed, quantity, left out), or the item added by hand.
  final TripItem? item;

  /// The rule the line comes from.
  final EffectiveRule? rule;
  final SupplyCheck? check;

  int get quantity => item?.quantity ?? computed;

  bool get packed => item?.packed ?? false;

  bool get skipped => item?.skipped ?? false;

  bool get changed => item?.quantity != null && item?.quantity != computed;
}

/// A rule as it applies to one person: a built-in one (maybe changed) or an own one.
typedef EffectiveRule = ({PackingRule rule, String key, bool builtIn, bool changed});

/// What the rules are worked out from: the trip's days and weather, the person and their supplies.
typedef PackingInput = ({
  Trip trip,
  DateTime start,
  DateTime end,
  UuidValue memberId,
  double supplyReserve,
  IList<PackingRule> rules,
  IList<Medicine> medicines,
  IList<MedicineUsage> usages,
  IList<MedicinePurchase> purchases,
  IList<TripItem> items,
});

/// Days of a trip, both ends included.
int tripDayCount(DateTime start, DateTime end) => math.max(
  1,
  DateTime.utc(end.year, end.month, end.day).difference(DateTime.utc(start.year, start.month, start.day)).inDays + 1,
);

/// The newest of [rows], by their last change.
T? _newest<T>(Iterable<T> rows, DateTime Function(T row) at) =>
    rows.isEmpty ? null : rows.reduce((a, b) => at(b).isAfter(at(a)) ? b : a);

/// The rules for [memberId]: every built-in one, replaced by that person's change or else a shared change, then the
/// own rules (shared and theirs). [name] gives a built-in rule's name.
List<EffectiveRule> effectiveRules(Iterable<PackingRule> rows, UuidValue memberId, String Function(String key) name) {
  DateTime at(PackingRule rule) => rule.updatedAt;
  return [
    for (final builtIn in builtInRules)
      switch (_newest(rows.where((row) => row.builtInKey == builtIn.key && row.memberId == memberId), at) ??
          _newest(rows.where((row) => row.builtInKey == builtIn.key && row.memberId == null), at)) {
        final row? => (rule: row, key: "rule:${builtIn.key}", builtIn: true, changed: true),
        null => (
          rule: builtInRow(builtIn, name(builtIn.key)),
          key: "rule:${builtIn.key}",
          builtIn: true,
          changed: false,
        ),
      },
    for (final row in rows)
      if (row.builtInKey == null && (row.memberId == null || row.memberId == memberId))
        (rule: row, key: "rule:${row.id}", builtIn: false, changed: false),
  ];
}

/// The trip's tags, one per line.
List<String> tripTags(Trip trip) =>
    (trip.tags ?? "").split("\n").map((tag) => tag.trim()).where((tag) => tag.isNotEmpty).toList();

/// [trip] with [tag] added, or taken off when it is there already (ignoring letter case).
Trip withTagToggled(Trip trip, String tag) {
  final tags = tripTags(trip);
  final others = tags.where((own) => own.toLowerCase() != tag.toLowerCase()).toList();
  final next = others.length < tags.length ? others : [...tags, tag];
  return trip.copyWith(tags: next.isEmpty ? null : next.join("\n"));
}

/// The tags to pick from: the usual ones, those of my and shared rules, then [extra] (e.g. the trip's own); each
/// once, ignoring letter case.
List<String> tagChoices(Iterable<PackingRule> rules, UuidValue? memberId, [Iterable<String> extra = const []]) {
  final choices = <String>[];
  void add(String tag) {
    if (!choices.any((own) => own.toLowerCase() == tag.toLowerCase())) choices.add(tag);
  }

  TripsConfig.tags.forEach(add);
  for (final rule in rules) {
    if (rule.memberId != null && rule.memberId != memberId) continue;
    if (rule.tag case final tag?) add(tag);
    if (rule.notTag case final tag?) add(tag);
  }
  extra.forEach(add);
  return choices;
}

/// Whether [rule] is on for a trip of [days] with this weather; weather rules stay off until the weather is known.
bool ruleApplies(PackingRule rule, Trip trip, int days, {required bool hasDiabetes}) {
  if (!rule.enabled) return false;
  if (rule.category == PackingCategory.diabetes && !hasDiabetes) return false;
  final tags = tripTags(trip);
  bool tagged(String tag) => tags.any((own) => own.toLowerCase() == tag.toLowerCase());
  if (rule.tag case final tag? when !tagged(tag)) return false;
  if (rule.notTag case final tag? when tagged(tag)) return false;
  if (rule.minNights case final nights? when days - 1 < nights) return false;
  if (rule.coldBelow case final limit?) {
    final min = trip.minTemp;
    if (min == null || min >= limit) return false;
  }
  if (rule.hotFrom case final limit?) {
    final max = trip.maxTemp;
    if (max == null || max < limit) return false;
  }
  if (rule.rain && (trip.rainDays ?? 0) == 0) return false;
  if (rule.snow && (trip.snowDays ?? 0) == 0) return false;
  return true;
}

/// How many [rule] asks for on a trip of [days]; clothes count at most the laundry days when there is laundry.
RuleReason ruleQuantity(PackingRule rule, Trip trip, int days) {
  final counted = trip.laundry && rule.category == PackingCategory.clothes
      ? math.min(days, TripsConfig.laundryDays)
      : days;
  return RuleReason(amount: rule.amount, everyDays: rule.everyDays, days: counted, extra: rule.extra);
}

extension RuleReasonX on RuleReason {
  int get quantity {
    final every = everyDays;
    final base = every == null || every <= 0 ? amount : amount * (days / every).ceil();
    return math.max(0, base + extra);
  }
}

/// How many units of a diabetes supply a trip from [start] to [end] needs, before the reserve.
({SupplySource source, double need}) supplyNeed(
  Medicine medicine,
  Iterable<MedicineUsage> usages,
  Iterable<MedicinePurchase> purchases,
  DateTime start,
  DateTime end,
) {
  final days = tripDayCount(start, end);
  final wear = medicine.wearDays;
  if (wear != null && wear > 0) {
    final since = medicine.inUseSince;
    if (since == null) return (source: SupplySource.wear, need: days / wear);
    var change = addDays(readDay(since), wear);
    while (change.isBefore(start)) {
      change = addDays(change, wear);
    }
    var changes = 0;
    while (!change.isAfter(end)) {
      changes++;
      change = addDays(change, wear);
    }
    return (source: SupplySource.changes, need: changes.toDouble());
  }
  final from = addDays(today(), -TripsConfig.usageWindowDays);
  final recent = [
    for (final usage in usages)
      if (usage.medicineId == medicine.id && !readDay(usage.usedOn).isBefore(from)) readDay(usage.usedOn),
  ];
  if (recent.length >= 2) {
    final oldest = recent.reduce((a, b) => a.isBefore(b) ? a : b);
    final span = math.max(-daysFromToday(oldest), TripsConfig.minUsageSpanDays);
    return (source: SupplySource.history, need: recent.length / span * days);
  }
  final purchase = _newest(
    purchases.where((p) => p.medicineId == medicine.id && (p.units ?? 0) > 0 && p.coverageDays > 0),
    (p) => p.purchasedOn,
  );
  if (purchase != null) {
    return (source: SupplySource.purchases, need: purchase.units! / purchase.coverageDays * days);
  }
  return (source: SupplySource.unknown, need: 1);
}

/// Units to pack: the need times the reserve, rounded up, at least one (a spare when nothing is due).
int supplyQuantity(SupplyReason reason) =>
    reason.source == SupplySource.unknown ? 1 : math.max(1, (reason.need * reason.reserve - 1e-9).ceil());

/// Pieces of [medicine] that will be changed before [start], from the wear time of one. None are counted when a
/// purchase is due before then: it fills the stock up again.
int _usedBefore(Medicine medicine, DateTime start) {
  final wear = medicine.wearDays;
  if (wear == null || wear <= 0) return 0;
  final next = medicine.nextPurchaseOn == null ? null : readDay(medicine.nextPurchaseOn!);
  if (next != null && !next.isBefore(today()) && !next.isAfter(start)) return 0;
  final since = medicine.inUseSince == null ? today() : readDay(medicine.inUseSince!);
  var change = addDays(since, wear);
  // Overdue: one new piece, from today.
  if (change.isBefore(today())) change = today();
  var used = 0;
  while (change.isBefore(start)) {
    used++;
    change = addDays(change, wear);
  }
  return used;
}

/// Whether the stock left on [start] covers [quantity], from when the next purchase is possible, and what runs out (a
/// prescription, the batch) before the trip is over on [end].
SupplyCheck supplyCheck(Medicine medicine, int quantity, DateTime start, DateTime end) {
  final stock = medicine.stock;
  final left = stock == null ? null : math.max(0, stock - _usedBefore(medicine, start));
  final short = left != null && left < quantity;
  final earliest = medicine.earliestPurchaseOn;
  final ends = medicine.prescriptionExpiresOn;
  return (
    stock: stock,
    left: left,
    short: short,
    buyFrom: short && earliest != null && daysFromToday(readDay(earliest)) > 0 ? readDay(earliest) : null,
    prescriptionEndsOn: ends != null && !readDay(ends).isAfter(end) ? readDay(ends) : null,
    expiresOn: expiryBefore(medicine, end),
  );
}

/// [memberId]'s diabetes supplies (theirs and the ones without a person).
List<Medicine> supplyOf(Iterable<Medicine> medicines, UuidValue memberId) => [
  for (final medicine in medicines)
    if (medicine.kind == MedicineKind.diabetes && (medicine.memberId == null || medicine.memberId == memberId))
      medicine,
];

/// The medicines [memberId] can pick for a trip: theirs and the shared ones. Diabetes supplies are not among them, they
/// get on the list by themselves ([supplyOf]).
({List<Medicine> own, List<Medicine> shared}) pickableMedicines(Iterable<Medicine> medicines, UuidValue memberId) {
  final kind = medicines.where((medicine) => medicine.kind == MedicineKind.medicine);
  return (
    own: kind.where((medicine) => medicine.memberId == memberId).toList(),
    shared: kind.where((medicine) => medicine.memberId == null).toList(),
  );
}

/// The [medicines] not on the list yet, or left out of it.
List<Medicine> medicinesToAdd(Iterable<Medicine> medicines, Iterable<PackingLine> lines) {
  final taken = {
    for (final line in lines)
      if (!line.skipped) line.key,
  };
  return medicines.where((medicine) => !taken.contains(medicineLineKey(medicine.id!))).toList();
}

/// "Apap 500 mg".
String medicineTitle(Medicine medicine) => [medicine.name, ?medicine.strength].join(" ");

/// The expiry date of [medicine] when it passes before [end], the last day of the trip; else null.
DateTime? expiryBefore(Medicine medicine, DateTime end) => switch (medicine.expiresOn) {
  final expires? when readDay(expires).isBefore(end) => readDay(expires),
  _ => null,
};

const _medicineKeyPrefix = "medicine:";

/// The key of the line for the picked medicine with [id].
String medicineLineKey(UuidValue id) => "$_medicineKeyPrefix$id";

/// One person's packing list: the rules that apply, their diabetes supplies, the medicines they picked, then what they
/// added by hand, with their own changes (packed, quantity, left out) on top. [name] gives a built-in rule's name.
List<PackingLine> workOutPackingList(PackingInput input, String Function(String key) name) {
  final days = tripDayCount(input.start, input.end);
  final supplies = supplyOf(input.medicines, input.memberId);
  final mine = input.items.where((item) => item.memberId == input.memberId).toList();
  TripItem? itemFor(String key) => _newest(mine.where((item) => item.lineKey == key), (item) => item.updatedAt);

  final lines = <PackingLine>[];
  for (final rule in effectiveRules(input.rules, input.memberId, name)) {
    if (!ruleApplies(rule.rule, input.trip, days, hasDiabetes: supplies.isNotEmpty)) continue;
    final reason = ruleQuantity(rule.rule, input.trip, days);
    if (reason.quantity == 0) continue;
    lines.add(
      PackingLine(
        key: rule.key,
        name: rule.rule.name,
        category: rule.rule.category,
        computed: reason.quantity,
        reason: reason,
        item: itemFor(rule.key),
        rule: rule,
      ),
    );
  }
  for (final medicine in supplies) {
    final need = supplyNeed(medicine, input.usages, input.purchases, input.start, input.end);
    final reason = SupplyReason(source: need.source, need: need.need, reserve: input.supplyReserve);
    final quantity = supplyQuantity(reason);
    final key = "supply:${medicine.id}";
    final item = itemFor(key);
    lines.add(
      PackingLine(
        key: key,
        name: medicine.name,
        category: PackingCategory.diabetes,
        computed: quantity,
        reason: reason,
        item: item,
        check: supplyCheck(medicine, item?.quantity ?? quantity, input.start, input.end),
      ),
    );
  }
  final picked = {
    for (final item in mine)
      if (item.lineKey case final key? when key.startsWith(_medicineKeyPrefix)) key,
  };
  for (final key in picked) {
    final item = itemFor(key);
    // Null once it is gone from the cabinet: it was picked, so it stays on the list under its stored name.
    final medicine = input.medicines.where((medicine) => medicineLineKey(medicine.id!) == key).firstOrNull;
    lines.add(
      PackingLine(
        key: key,
        name: medicine == null ? item?.name ?? "" : medicineTitle(medicine),
        category: PackingCategory.health,
        computed: 1,
        reason: MedicineReason(expiresOn: medicine == null ? null : expiryBefore(medicine, input.end)),
        item: item,
      ),
    );
  }
  for (final item in mine) {
    if (item.lineKey != null) continue;
    lines.add(
      PackingLine(
        key: "item:${item.id}",
        name: item.name ?? "",
        category: item.category ?? PackingCategory.other,
        computed: item.quantity ?? 1,
        reason: const ManualReason(),
        item: item,
      ),
    );
  }
  return lines.stableSortedBy((line) => line.category.index);
}

/// The lines still to pack: neither packed nor left out.
List<PackingLine> leftToPack(Iterable<PackingLine> lines) =>
    lines.where((line) => !line.packed && !line.skipped).toList();

/// Packed lines and all lines that are not left out.
({int packed, int total}) packingProgress(Iterable<PackingLine> lines) {
  final taken = lines.where((line) => !line.skipped);
  return (packed: taken.where((line) => line.packed).length, total: taken.length);
}

/// The rule row that makes [line]'s new quantity the rule for [memberId] from now on: a per-day rule keeps its pace
/// and moves its spare by the difference, a once-per-trip rule takes the quantity as it is.
PackingRule learnedQuantity(EffectiveRule rule, PackingLine line, int quantity, UuidValue memberId, DateTime now) {
  final base = ownRuleRow(rule, memberId, now);
  final reason = line.reason;
  return base.everyDays == null || reason is! RuleReason
      ? base.copyWith(amount: quantity, extra: 0)
      : base.copyWith(extra: base.extra + quantity - reason.quantity);
}

/// The rule row that switches [rule] off for [memberId].
PackingRule learnedSkip(EffectiveRule rule, UuidValue memberId, DateTime now) =>
    ownRuleRow(rule, memberId, now).copyWith(enabled: false);

/// [memberId]'s own copy of [rule]: an own rule itself, their existing change of a built-in one, or a new row that
/// replaces the built-in one for them.
PackingRule ownRuleRow(EffectiveRule rule, UuidValue memberId, DateTime now) {
  final row = rule.rule;
  if (!rule.builtIn || (row.id != null && row.memberId == memberId)) return row.copyWith(updatedAt: now);
  return PackingRule(
    builtInKey: row.builtInKey,
    name: row.name,
    category: row.category,
    amount: row.amount,
    everyDays: row.everyDays,
    extra: row.extra,
    coldBelow: row.coldBelow,
    hotFrom: row.hotFrom,
    rain: row.rain,
    snow: row.snow,
    tag: row.tag,
    notTag: row.notTag,
    minNights: row.minNights,
    memberId: memberId,
    enabled: row.enabled,
    updatedAt: now,
  );
}
