import "package:domownik_client/domownik_client.dart";

import "../../../config/trips_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../utils/dates.dart";
import "../../../utils/format_quantity.dart";
import "packing.dart";

/// "20–28 grudnia · 9 dni".
String tripDatesLabel(DateTime start, DateTime end) {
  final days = t.trips.days(n: tripDayCount(start, end));
  return "${formatDayRange(start, end)} · $days";
}

/// "−1…6°C · deszcz 2 dni", or null without weather.
String? weatherLabel(Trip trip) {
  final (min, max) = (trip.minTemp, trip.maxTemp);
  if (min == null || max == null) return null;
  final w = t.trips.weather;
  final rain = trip.rainDays ?? 0;
  final snow = trip.snowDays ?? 0;
  final manual = trip.weatherSource == TripWeatherSource.manual;
  return [
    w.temps(min: min.round(), max: max.round()),
    if (snow > 0 && manual) w.snowy else if (snow > 0) w.snow(n: snow),
    if (rain > 0 && manual) w.rainy else if (rain > 0) w.rain(n: rain),
    if (rain == 0 && snow == 0) w.dry,
  ].join(" · ");
}

/// Where the weather comes from: "Prognoza · Zakopane, Polska".
String? weatherSourceLabel(Trip trip, int tripDays) {
  final place = trip.weatherPlace ?? trip.destination ?? "";
  final w = t.trips.weather;
  return switch (trip.weatherSource) {
    TripWeatherSource.forecast when (trip.weatherDays ?? tripDays) < tripDays => w.forecastPart(
      n: trip.weatherDays ?? 0,
      place: place,
    ),
    TripWeatherSource.forecast => w.forecast(place: place),
    TripWeatherSource.lastYear => w.lastYear(place: place),
    TripWeatherSource.manual => w.manual,
    null => null,
  };
}

String categoryName(PackingCategory category) {
  final c = t.trips.categories;
  return switch (category) {
    PackingCategory.clothes => c.clothes,
    PackingCategory.toiletries => c.toiletries,
    PackingCategory.health => c.health,
    PackingCategory.diabetes => c.diabetes,
    PackingCategory.documents => c.documents,
    PackingCategory.electronics => c.electronics,
    PackingCategory.gear => c.gear,
    PackingCategory.other => c.other,
  };
}

/// How a rule counts: "1 na dzień × 9 dni +1 zapasu", "raz na wyjazd".
String countLabel(int amount, int? everyDays, int days, int extra) {
  final r = t.trips.reason;
  final daysLabel = t.trips.days(n: days);
  return [
    switch (everyDays) {
      null || <= 0 => amount == 1 ? r.once : r.perTrip(amount: amount),
      1 => r.daily(amount: amount, days: daysLabel),
      final every => r.every(amount: amount, every: every, days: daysLabel),
    },
    if (extra > 0) r.extra(n: extra) else if (extra < 0) "−${-extra}",
  ].join(" ");
}

/// How a rule counts, without a trip: "1 na dzień +1", "2 na wyjazd".
String ruleCountLabel(PackingRule rule) {
  final r = t.trips.reason;
  return [
    switch (rule.everyDays) {
      null || <= 0 => rule.amount == 1 ? r.once : r.perTrip(amount: rule.amount),
      1 => r.perDay(amount: rule.amount),
      final every => r.perEvery(amount: rule.amount, every: every),
    },
    if (rule.extra > 0) r.extra(n: rule.extra) else if (rule.extra < 0) "−${-rule.extra}",
  ].join(" ");
}

/// Why [line] has its quantity, shown under it.
String reasonLabel(PackingLine line) {
  final r = t.trips.reason;
  final text = switch (line.reason) {
    RuleReason(:final amount, :final everyDays, :final days, :final extra) => countLabel(
      amount,
      everyDays,
      days,
      extra,
    ),
    SupplyReason(source: SupplySource.unknown) => r.unknown,
    SupplyReason(:final source, :final need, :final reserve) => [
      switch (source) {
        SupplySource.changes => r.changes(n: need.round()),
        SupplySource.wear => r.wear(need: _decimal(need)),
        SupplySource.history => r.history(need: _decimal(need)),
        SupplySource.purchases => r.purchases(need: _decimal(need)),
        SupplySource.unknown => r.unknown,
      },
      r.reserve(reserve: formatQuantity(reserve, null)),
    ].join(" "),
    MedicineReason() => r.medicine,
    ManualReason() => r.manual,
  };
  return line.changed ? "$text · ${r.computed(n: line.computed)}" : text;
}

/// What to watch out for: a medicine that expires before the trip is over, or what a diabetes supply's stock and papers
/// say. Null when all is fine.
String? lineWarning(PackingLine line) {
  if (line.reason case MedicineReason(:final expiresOn?)) return t.trips.warnings.expires(day: formatDay(expiresOn));
  final check = line.check;
  if (check == null) return null;
  final w = t.trips.warnings;
  final parts = [
    if (check.short && check.left == check.stock)
      w.short(stock: check.stock ?? 0, need: line.quantity)
    else if (check.short)
      w.shortByThen(left: check.left ?? 0, need: line.quantity),
    if (check.buyFrom case final day?) w.buyFrom(day: formatDay(day)),
    if (check.prescriptionEndsOn case final day?) w.prescription(day: formatDay(day)),
    if (check.expiresOn case final day?) w.expiresBatch(day: formatDay(day)),
  ];
  return parts.isEmpty ? null : parts.join(" · ");
}

/// How a tag is shown. The usual ones ([TripsConfig.tags]) are stored in Polish on every phone and shown in the app's
/// language; the others are as typed.
String tagLabel(String tag) {
  final names = t.trips.tagNames;
  return switch (tag) {
    TripsConfig.mountainsTag => names.mountains,
    TripsConfig.beachTag => names.beach,
    TripsConfig.abroadTag => names.abroad,
    TripsConfig.workTag => names.work,
    _ => tag,
  };
}

/// The conditions of a rule: "poniżej 5°C · gdy pada · tag: góry · bez tagu: plaża".
String ruleConditionsLabel(PackingRule rule) {
  final w = t.trips.rules.when;
  return [
    if (rule.coldBelow case final n?) w.cold(n: n),
    if (rule.hotFrom case final n?) w.hot(n: n),
    if (rule.rain) w.rain,
    if (rule.snow) w.snow,
    if (rule.tag case final tag?) w.tag(tag: tagLabel(tag)),
    if (rule.notTag case final tag?) w.notTag(tag: tagLabel(tag)),
    if (rule.minNights case final n?) w.nights(n: n),
  ].join(" · ");
}

String _decimal(double value) => formatQuantity((value * 10).round() / 10, null);

/// "8:00".
String hourLabel(int hour) => "$hour:00";

/// "Na dworze 8:00–22:00", or "Na dworze cały dzień" when no hours are set.
String outdoorLabel(Trip trip) {
  final o = t.trips.outdoor;
  return switch ((trip.outdoorFrom, trip.outdoorTo)) {
    (final from?, final to?) when from != to => o.hours(from: hourLabel(from), to: hourLabel(to)),
    _ => o.allDay,
  };
}
