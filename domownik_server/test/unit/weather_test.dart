import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/web/weather_summary.dart";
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

  test("a trip a year ahead or later gets the last year whose days are measured already", () {
    final today = DateTime.utc(2026, 12, 23);
    final far = weatherRange(DateTime.utc(2028, 2, 10), DateTime.utc(2028, 2, 17), today);
    expect((far.from, far.to), (DateTime.utc(2026, 2, 10), DateTime.utc(2026, 2, 17)));
    // A year before, it ended three days ago: too fresh for the archive.
    final near = weatherRange(DateTime.utc(2027, 12, 15), DateTime.utc(2027, 12, 20), today);
    expect((near.from, near.to), (DateTime.utc(2025, 12, 15), DateTime.utc(2025, 12, 20)));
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

  group("outdoor hours", () {
    test("none, or a whole day, means the daily summary", () {
      expect(outdoorHours(null, 22), isNull);
      expect(outdoorHours(8, 8), isNull);
      expect(outdoorHours(0, 24), isNull);
      expect(outdoorHours(8, 22), (from: 8, to: 22));
      expect(outdoorHours(20, 2), (from: 20, to: 2));
    });

    test("an evening out spans midnight", () {
      const hours = (from: 20, to: 2);
      expect(isOutdoorHour(21, hours), isTrue);
      expect(isOutdoorHour(1, hours), isTrue);
      expect(isOutdoorHour(2, hours), isFalse);
      expect(isOutdoorHour(12, hours), isFalse);
    });

    test("cold nights indoors are left out of the temperatures and the rain", () {
      String hour(int day, int h) =>
          '"2026-12-2$day'
          'T${h.toString().padLeft(2, "0")}:00"';
      final times = [
        for (final day in [0, 1])
          for (var h = 0; h < 24; h++) hour(day, h),
      ];
      // Nights (before 8) at -6 °C with rain at 3 am, days at 4 °C, evenings at 1 °C.
      int temp(int h) => h < 8 ? -6 : (h < 18 ? 4 : 1);
      int rainAt(int h) => h == 3 ? 5 : 0;
      final temps = [
        for (final _ in [0, 1])
          for (var h = 0; h < 24; h++) temp(h),
      ];
      final rain = [
        for (final _ in [0, 1])
          for (var h = 0; h < 24; h++) rainAt(h),
      ];
      final body =
          '{"hourly":{"time":[${times.join(",")}],"temperature_2m":[${temps.join(",")}],'
          '"precipitation":[${rain.join(",")}],"snowfall":[${List.filled(48, 0).join(",")}]}}';
      final day = summarizeHourlyWeather(body, (from: 8, to: 22))!;
      expect(day.minTemp, 1);
      expect(day.maxTemp, 4);
      expect(day.rainDays, 0);
      expect(day.days, 2);
      final night = summarizeHourlyWeather(body, (from: 22, to: 6))!;
      expect(night.minTemp, -6);
      expect(night.rainDays, 1);
      // The small hours of the first day belong to the night before the trip.
      expect(night.days, 2);
      expect(summarizeHourlyWeather("{}", (from: 8, to: 22)), isNull);
    });
  });
}
