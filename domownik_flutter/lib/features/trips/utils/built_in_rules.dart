import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/trips_config.dart";

/// A built-in packing rule before it gets its name: the starting set every list is worked out from, so nobody has to
/// set anything up. Each can be changed or switched off per person (a PackingRule row with its key).
typedef BuiltInRule = ({
  String key,
  PackingCategory category,
  int amount,
  int? everyDays,
  int extra,
  int? coldBelow,
  int? hotFrom,
  bool rain,
  bool snow,
  String? tag,
  int? minNights,
});

BuiltInRule _rule(
  String key,
  PackingCategory category, {
  int amount = 1,
  int? everyDays,
  int extra = 0,
  int? coldBelow,
  int? hotFrom,
  bool rain = false,
  bool snow = false,
  String? tag,
  int? minNights,
}) => (
  key: key,
  category: category,
  amount: amount,
  everyDays: everyDays,
  extra: extra,
  coldBelow: coldBelow,
  hotFrom: hotFrom,
  rain: rain,
  snow: snow,
  tag: tag,
  minNights: minNights,
);

/// The built-in rules in list order. Keys are stable (stored in rows that change them) and name the translations in
/// `trips.builtIn`.
final builtInRules = <BuiltInRule>[
  _rule("underwear", PackingCategory.clothes, everyDays: 1, extra: 1),
  _rule("socks", PackingCategory.clothes, everyDays: 1, extra: 1),
  _rule("tshirts", PackingCategory.clothes, everyDays: 1),
  _rule("trousers", PackingCategory.clothes, everyDays: 3),
  _rule("shorts", PackingCategory.clothes, everyDays: 3, hotFrom: 22),
  _rule("sweater", PackingCategory.clothes, coldBelow: 16),
  _rule("fleece", PackingCategory.clothes, coldBelow: 6),
  _rule("thermals", PackingCategory.clothes, amount: 2, coldBelow: 0),
  _rule("pajamas", PackingCategory.clothes),
  _rule("jacket", PackingCategory.clothes, coldBelow: 12),
  _rule("rainJacket", PackingCategory.clothes, rain: true),
  _rule("hatGloves", PackingCategory.clothes, coldBelow: 3),
  _rule("swimsuit", PackingCategory.clothes, hotFrom: 25),
  _rule("spareShoes", PackingCategory.clothes, minNights: 3),
  _rule("sunCap", PackingCategory.clothes, hotFrom: 24),
  _rule("toothbrush", PackingCategory.toiletries),
  _rule("toothpaste", PackingCategory.toiletries),
  _rule("deodorant", PackingCategory.toiletries),
  _rule("shampoo", PackingCategory.toiletries, minNights: 2),
  _rule("razor", PackingCategory.toiletries, minNights: 2),
  _rule("sunscreen", PackingCategory.toiletries, hotFrom: 20),
  _rule("dailyMedicines", PackingCategory.health),
  _rule("painkillers", PackingCategory.health),
  _rule("plasters", PackingCategory.health),
  _rule("glucose", PackingCategory.diabetes),
  _rule("glucometer", PackingCategory.diabetes),
  _rule("coolingCase", PackingCategory.diabetes, hotFrom: 25),
  _rule("idCard", PackingCategory.documents),
  _rule("wallet", PackingCategory.documents),
  _rule("passport", PackingCategory.documents, tag: TripsConfig.abroadTag),
  _rule("insuranceCard", PackingCategory.documents, tag: TripsConfig.abroadTag),
  _rule("phoneCharger", PackingCategory.electronics),
  _rule("powerbank", PackingCategory.electronics),
  _rule("headphones", PackingCategory.electronics),
  _rule("laptop", PackingCategory.electronics, tag: "praca"),
  _rule("umbrella", PackingCategory.gear, rain: true),
  _rule("sunglasses", PackingCategory.gear, hotFrom: 18),
  _rule("waterBottle", PackingCategory.gear),
  _rule("backpack", PackingCategory.gear, tag: TripsConfig.mountainsTag),
  _rule("hikingBoots", PackingCategory.gear, tag: TripsConfig.mountainsTag),
  _rule("beachTowel", PackingCategory.gear, tag: TripsConfig.beachTag),
];

/// [rule] as a PackingRule named [name], the shape stored when someone changes it.
PackingRule builtInRow(BuiltInRule rule, String name) => PackingRule(
  builtInKey: rule.key,
  name: name,
  category: rule.category,
  amount: rule.amount,
  everyDays: rule.everyDays,
  extra: rule.extra,
  coldBelow: rule.coldBelow,
  hotFrom: rule.hotFrom,
  rain: rule.rain,
  snow: rule.snow,
  tag: rule.tag,
  minNights: rule.minNights,
  updatedAt: clock.now().toUtc(),
);
