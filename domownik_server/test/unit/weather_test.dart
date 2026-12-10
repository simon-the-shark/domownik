import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/web/weather_endpoint.dart";
import "package:test/test.dart";

void main() {
  group("weatherRange", () {
    final today = DateTime.utc(2026, 12, 10);

    test("uses the forecast for a trip within 16 days", () {
      final range = weatherRange(DateTime.utc(2026, 12, 20), DateTime.utc(2026, 12, 23), today);
      expect(range.source, TripWeatherSource.forecast);
      expect(range.from, DateTime.utc(2026, 12, 20));
      expect(range.to, DateTime.utc(2026, 12, 23));
    });

    test("cuts the forecast at its last day", () {
      final range = weatherRange(DateTime.utc(2026, 12, 22), DateTime.utc(2027, 1, 6), today);
      expect(range.source, TripWeatherSource.forecast);
      expect(range.to, DateTime.utc(2026, 12, 25));
    });

    test("starts the forecast today for a trip that already started", () {
      final range = weatherRange(DateTime.utc(2026, 12, 8), DateTime.utc(2026, 12, 12), today);
      expect(range.from, today);
    });

    test("takes the same days a year ago beyond the forecast", () {
      final range = weatherRange(DateTime.utc(2027, 2), DateTime.utc(2027, 2, 7), today);
      expect(range.source, TripWeatherSource.lastYear);
      expect(range.from, DateTime.utc(2026, 2));
      expect(range.to, DateTime.utc(2026, 2, 7));
    });
  });

  test("summarizeDailyWeather finds the extremes and the rainy and snowy days", () {
    const body =
        '{"daily":{"time":["2026-12-20","2026-12-21","2026-12-22","2026-12-23"],'
        '"temperature_2m_max":[4.1,6.0,null,1.5],"temperature_2m_min":[-1.2,2.0,0.0,-5.5],'
        '"precipitation_sum":[0.0,3.2,1.0,4.0],"snowfall_sum":[0.0,0.0,0.0,2.1]}}';
    final summary = summarizeDailyWeather(body)!;
    expect(summary.days, 3);
    expect(summary.minTemp, -5.5);
    expect(summary.maxTemp, 6.0);
    expect(summary.rainDays, 1);
    expect(summary.snowDays, 1);
    expect(summarizeDailyWeather("{}"), isNull);
    expect(summarizeDailyWeather("nie json"), isNull);
  });

  test("parseGeocoding takes the first place with its country", () {
    const body = '{"results":[{"name":"Zakopane","latitude":49.29899,"longitude":19.94885,"country":"Polska"}]}';
    final place = parseGeocoding(body)!;
    expect(place.label, "Zakopane, Polska");
    expect(place.latitude, closeTo(49.299, 0.001));
    expect(parseGeocoding('{"generationtime_ms":0.5}'), isNull);
  });
}
