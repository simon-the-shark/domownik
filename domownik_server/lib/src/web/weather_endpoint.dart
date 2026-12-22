import "package:serverpod/serverpod.dart";

import "../core/days.dart";
import "../core/recent_cache.dart";
import "../generated/protocol.dart";
import "weather_summary.dart";
import "web_fetch.dart";

/// The weather for a trip from Open-Meteo (free, no key): the forecast while the trip is within its reach, otherwise
/// the same days a year ago as a typical weather. Only the destination's name leaves the server, never who travels.
class WeatherEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _places = RecentCache<GeoPlace>(maxEntries: 500);
  static final _weather = RecentCache<TripWeather>(maxEntries: 500, keepFor: const Duration(hours: 3));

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
    final range = weatherRange(utcDay(startsOn), utcDay(endsOn), utcDay(now));
    final hours = outdoorHours(outdoorFrom, outdoorTo);
    final key = "${query.toLowerCase()} ${dayKey(range.from)} ${dayKey(range.to)} ${hours ?? ""}";
    if (_weather.get(key, now) case final cached?) return cached;

    final place = await _find(session, query, now);
    final host = range.source == TripWeatherSource.forecast ? "api.open-meteo.com/v1/forecast" : _archive;
    final url = Uri.parse("https://$host").replace(
      queryParameters: {
        "latitude": "${place.latitude}",
        "longitude": "${place.longitude}",
        if (hours == null) "daily": "temperature_2m_max,temperature_2m_min,precipitation_sum,snowfall_sum",
        if (hours != null) "hourly": "temperature_2m,precipitation,snowfall",
        "timezone": "auto",
        "start_date": dayKey(range.from),
        "end_date": dayKey(range.to),
      },
    );
    final body = await WebFetch.text(session, url, accept: "application/json");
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
    _weather.put(key, weather, now);
    return weather;
  }

  static const _archive = "archive-api.open-meteo.com/v1/archive";

  /// Tries the whole destination, then its comma-separated parts ("Zakopane, ul. Krupówki 12" → "Zakopane").
  Future<GeoPlace> _find(Session session, String query, DateTime now) async {
    final candidates = {query, for (final part in query.split(",")) part.trim()}.where((part) => part.isNotEmpty);
    for (final candidate in candidates.take(_maxLookups)) {
      final key = candidate.toLowerCase();
      if (_places.get(key, now) case final place?) return place;
      final url = Uri.parse("https://geocoding-api.open-meteo.com/v1/search")
          .replace(queryParameters: {"name": candidate, "count": "1", "language": "pl", "format": "json"});
      final place = parseGeocoding(await WebFetch.text(session, url, accept: "application/json"));
      if (place == null) continue;
      _places.put(key, place, now);
      return place;
    }
    throw WebFetchException(reason: WebFetchError.notFound);
  }

  static const _maxLookups = 3;
}
