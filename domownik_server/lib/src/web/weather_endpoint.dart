import "dart:convert";

import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "web_fetch.dart";

/// The weather for a trip from Open-Meteo (free, no key): the forecast while the trip is within its reach, otherwise
/// the same days a year ago as a typical weather. Only the destination's name leaves the server, never who travels.
class WeatherEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _cacheFor = Duration(hours: 3);

  static final _places = <String, GeoPlace>{};
  static final _weather = <String, ({TripWeather weather, DateTime at})>{};

  /// The weather at [destination] from [startsOn] to [endsOn] (days, inclusive), summed up for the packing rules.
  /// With [outdoorFrom] and [outdoorTo] (hours, local time there) only those hours of each day count.
  /// Throws [WebFetchException] notFound when the place is unknown, unreachable when Open-Meteo does not answer.
  Future<TripWeather> forTrip(
    Session session,
    String destination,
    DateTime startsOn,
    DateTime endsOn, [
    int? outdoorFrom,
    int? outdoorTo,
  ]) async {
    final query = destination.trim();
    if (query.isEmpty || endsOn.isBefore(startsOn)) throw WebFetchException(reason: WebFetchError.notFound);
    final now = DateTime.now().toUtc();
    final range = weatherRange(_day(startsOn), _day(endsOn), _day(now));
    final hours = outdoorHours(outdoorFrom, outdoorTo);
    final key = "${query.toLowerCase()} ${_format(range.from)} ${_format(range.to)} ${hours ?? ""}";
    final cached = _weather[key];
    if (cached != null && now.difference(cached.at) < _cacheFor) return cached.weather;

    final place = await _find(query);
    final host = range.source == TripWeatherSource.forecast ? "api.open-meteo.com/v1/forecast" : _archive;
    final url = Uri.parse("https://$host").replace(
      queryParameters: {
        "latitude": "${place.latitude}",
        "longitude": "${place.longitude}",
        if (hours == null) "daily": "temperature_2m_max,temperature_2m_min,precipitation_sum,snowfall_sum",
        if (hours != null) "hourly": "temperature_2m,precipitation,snowfall",
        "timezone": "auto",
        "start_date": _format(range.from),
        "end_date": _format(range.to),
      },
    );
    final body = await WebFetch.text(url, accept: "application/json");
    final summary = hours == null ? summarizeDailyWeather(body) : summarizeHourlyWeather(body, hours);
    if (summary == null) throw WebFetchException(reason: WebFetchError.notFound);
    final weather = TripWeather(
      source: range.source,
      place: place.label,
      minTemp: summary.minTemp,
      maxTemp: summary.maxTemp,
      rainDays: summary.rainDays,
      snowDays: summary.snowDays,
      days: summary.days,
    );
    _weather[key] = (weather: weather, at: now);
    return weather;
  }

  static const _archive = "archive-api.open-meteo.com/v1/archive";

  /// Tries the whole destination, then its comma-separated parts ("Zakopane, ul. Krupówki 12" → "Zakopane").
  Future<GeoPlace> _find(String query) async {
    final candidates = {query, for (final part in query.split(",")) part.trim()}.where((part) => part.isNotEmpty);
    for (final candidate in candidates.take(_maxLookups)) {
      final key = candidate.toLowerCase();
      if (_places[key] case final place?) return place;
      final url = Uri.parse("https://geocoding-api.open-meteo.com/v1/search")
          .replace(queryParameters: {"name": candidate, "count": "1", "language": "pl", "format": "json"});
      final place = parseGeocoding(await WebFetch.text(url, accept: "application/json"));
      if (place != null) return _places[key] = place;
    }
    throw WebFetchException(reason: WebFetchError.notFound);
  }

  static const _maxLookups = 3;

  static DateTime _day(DateTime day) => DateTime.utc(day.year, day.month, day.day);

  static String _format(DateTime day) =>
      "${day.year.toString().padLeft(4, "0")}-${day.month.toString().padLeft(2, "0")}-"
      "${day.day.toString().padLeft(2, "0")}";
}

/// The forecast reaches this many days ahead, today included.
const forecastDays = 16;

/// The longest stretch asked for: a longer trip is summed up from its first weeks.
const maxWeatherDays = 31;

/// Which days to ask for and from where. Within the forecast's reach: the forecast from today (or the first day) to
/// the last day it reaches. Beyond it, or for days already past: the same days a year ago.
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
  DateTime yearBefore(DateTime day) => DateTime.utc(day.year - 1, day.month, day.day);
  return (source: TripWeatherSource.lastYear, from: yearBefore(startsOn), to: yearBefore(end));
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
        ? DateTime.parse(time.substring(0, 10)).subtract(const Duration(days: 1)).toIso8601String().substring(0, 10)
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
