import "dart:convert";

import "../core/days.dart";
import "../generated/protocol.dart";

/// The forecast reaches this many days ahead, today included.
const forecastDays = 16;

/// The archive of measured weather is complete up to about this many days ago.
const archiveDelayDays = 7;

/// The longest stretch asked for: a longer trip is summed up from its first weeks.
const maxWeatherDays = 31;

/// Which days to ask for and from where. Within the forecast's reach: the forecast from today (or the first day) to
/// the last day it reaches. Beyond it, or for days already past: the same days a year ago (or the last year that has
/// them measured).
({TripWeatherSource source, DateTime from, DateTime to}) weatherRange(
  DateTime startsOn,
  DateTime endsOn,
  DateTime today,
) {
  var end = endsOn;
  if (end.difference(startsOn).inDays >= maxWeatherDays) end = startsOn.add(const Duration(days: maxWeatherDays - 1));
  final lastForecast = today.add(const Duration(days: forecastDays - 1));
  if (!end.isBefore(today) && !startsOn.isAfter(lastForecast)) {
    return (
      source: TripWeatherSource.forecast,
      from: startsOn.isBefore(today) ? today : startsOn,
      to: end.isAfter(lastForecast) ? lastForecast : end,
    );
  }
  DateTime before(DateTime day, int years) => DateTime.utc(day.year - years, day.month, day.day);
  // A trip about a year ahead or later: last year's days have not been measured yet either.
  final measured = today.subtract(const Duration(days: archiveDelayDays));
  var years = 1;
  while (before(end, years).isAfter(measured)) {
    years++;
  }
  return (source: TripWeatherSource.lastYear, from: before(startsOn, years), to: before(end, years));
}

/// A day with at least this much rain (mm) counts as rainy.
const rainyDayMm = 1.0;

/// A day with at least this much fresh snow (cm) counts as snowy.
const snowyDayCm = 0.5;

/// The hours of a day spent outside, from [from] up to [to] (0–24), or null for the whole day (either missing, or
/// they cover all of it). [to] before [from] spans midnight (20 → 2).
({int from, int to})? outdoorHours(int? from, int? to) {
  if (from == null || to == null) return null;
  final (start, end) = (from.clamp(0, 24) % 24, to.clamp(0, 24) % 24);
  return start == end ? null : (from: start, to: end);
}

/// Whether [hour] (0–23) is within [hours].
bool isOutdoorHour(int hour, ({int from, int to}) hours) =>
    hours.from < hours.to ? hour >= hours.from && hour < hours.to : hour >= hours.from || hour < hours.to;

/// Open-Meteo's hourly series summed up like [summarizeDailyWeather], counting only the [hours] spent outside: the
/// extremes of those hours, and a day is rainy or snowy by what falls in them. Null when no hour is usable.
({double minTemp, double maxTemp, int rainDays, int snowDays, int days})? summarizeHourlyWeather(
  String body,
  ({int from, int to}) hours,
) {
  final hourly = switch (_decode(body)) {
    {"hourly": final Map<String, Object?> hourly} => hourly,
    _ => null,
  };
  if (hourly == null) return null;
  final times = switch (hourly["time"]) {
    final List<Object?> values => values,
    _ => const <Object?>[],
  };
  List<double?> series(String name) => _series(hourly[name]);
  final temps = series("temperature_2m");
  final rain = series("precipitation");
  final snow = series("snowfall");
  double? minTemp;
  double? maxTemp;
  // Per day ("2026-12-20"): rain and snow that fell in the outdoor hours.
  final days = <String, ({double rain, double snow})>{};
  final firstDay = switch (times.firstOrNull) {
    final String time when time.length >= 10 => time.substring(0, 10),
    _ => "",
  };
  for (var i = 0; i < times.length && i < temps.length; i++) {
    final (time, temp) = (times[i], temps[i]);
    if (time is! String || temp == null || time.length < 13) continue;
    final hour = int.tryParse(time.substring(11, 13));
    if (hour == null || !isOutdoorHour(hour, hours)) continue;
    // A night out past midnight belongs to the day it started.
    final day = hours.from > hours.to && hour < hours.to
        ? dayKey(DateTime.parse("${time.substring(0, 10)}T00:00:00Z").subtract(const Duration(days: 1)))
        : time.substring(0, 10);
    // The small hours of the first day close the night before the trip.
    if (day.compareTo(firstDay) < 0) continue;
    minTemp = minTemp == null || temp < minTemp ? temp : minTemp;
    maxTemp = maxTemp == null || temp > maxTemp ? temp : maxTemp;
    final sums = days[day] ?? (rain: 0.0, snow: 0.0);
    days[day] = (
      rain: sums.rain + (i < rain.length ? rain[i] ?? 0 : 0),
      snow: sums.snow + (i < snow.length ? snow[i] ?? 0 : 0),
    );
  }
  if (minTemp == null || maxTemp == null) return null;
  var rainDays = 0;
  var snowDays = 0;
  for (final day in days.values) {
    if (day.snow >= snowyDayCm) {
      snowDays++;
    } else if (day.rain >= rainyDayMm) {
      rainDays++;
    }
  }
  return (minTemp: minTemp, maxTemp: maxTemp, rainDays: rainDays, snowDays: snowDays, days: days.length);
}

List<double?> _series(Object? values) => switch (values) {
  final List<Object?> values => [
    for (final value in values)
      if (value is num) value.toDouble() else null,
  ],
  _ => const [],
};

/// Open-Meteo's daily series summed up, or null when the response has no usable day.
({double minTemp, double maxTemp, int rainDays, int snowDays, int days})? summarizeDailyWeather(String body) {
  final daily = switch (_decode(body)) {
    {"daily": final Map<String, Object?> daily} => daily,
    _ => null,
  };
  if (daily == null) return null;
  List<double?> series(String name) => _series(daily[name]);
  final highs = series("temperature_2m_max");
  final lows = series("temperature_2m_min");
  final rain = series("precipitation_sum");
  final snow = series("snowfall_sum");
  double? minTemp;
  double? maxTemp;
  var rainDays = 0;
  var snowDays = 0;
  var days = 0;
  for (var i = 0; i < highs.length && i < lows.length; i++) {
    final (high, low) = (highs[i], lows[i]);
    if (high == null || low == null) continue;
    days++;
    minTemp = minTemp == null || low < minTemp ? low : minTemp;
    maxTemp = maxTemp == null || high > maxTemp ? high : maxTemp;
    final snowCm = i < snow.length ? snow[i] ?? 0 : 0;
    final rainMm = i < rain.length ? rain[i] ?? 0 : 0;
    if (snowCm >= snowyDayCm) {
      snowDays++;
    } else if (rainMm >= rainyDayMm) {
      rainDays++;
    }
  }
  if (minTemp == null || maxTemp == null) return null;
  return (minTemp: minTemp, maxTemp: maxTemp, rainDays: rainDays, snowDays: snowDays, days: days);
}

/// The first place of an Open-Meteo geocoding response, or null when nothing was found.
GeoPlace? parseGeocoding(String body) {
  final first = switch (_decode(body)) {
    {"results": [final Map<String, Object?> first, ...]} => first,
    _ => null,
  };
  if (first == null) return null;
  final (latitude, longitude, name) = (first["latitude"], first["longitude"], first["name"]);
  if (latitude is! num || longitude is! num || name is! String) return null;
  final country = first["country"];
  return (
    latitude: latitude.toDouble(),
    longitude: longitude.toDouble(),
    label: country is String && country.isNotEmpty ? "$name, $country" : name,
  );
}

/// A place found for a destination.
typedef GeoPlace = ({double latitude, double longitude, String label});

Object? _decode(String body) {
  try {
    return jsonDecode(body);
  } on FormatException {
    return null;
  }
}
