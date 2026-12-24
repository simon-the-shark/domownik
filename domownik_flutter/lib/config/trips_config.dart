/// Trips and their packing lists.
abstract class TripsConfig {
  /// Calendar events this many days ahead are offered as trips to pack for.
  static const lookAheadDays = 90;

  /// SharedPreferences key of the events the person said are not trips.
  static const dismissedSuggestionsKey = "trips.dismissedSuggestions";

  /// Dziś shows a trip this many days before its first day.
  static const upcomingDays = 7;

  /// Beginnings of words in an event's title that mark a trip even when it lasts one day (matched without Polish
  /// letters, any case).
  static const keywords = ["wyjazd", "urlop", "wakacj", "wycieczk", "ferie", "delegacj", "lot", "trip", "vacation"];

  /// An event with hours that ends the next day counts as a trip from this length on.
  static const shortestNightAway = Duration(hours: 12);

  /// With laundry on the spot, clothes are counted for at most this many days.
  static const laundryDays = 7;

  /// Diabetes supplies are multiplied by this unless changed for a trip.
  static const defaultSupplyReserve = 2.0;

  /// Reserve choices offered on a list.
  static const supplyReserves = [1.0, 1.5, 2.0, 3.0];

  /// Usage history of a supply looked at to work out how fast it goes.
  static const usageWindowDays = 180;

  /// The shortest stretch a usage rate is worked out over, so two uses on one day don't make a huge rate.
  static const minUsageSpanDays = 14;

  /// A forecast older than this is fetched again when the trip is opened.
  static const weatherStaleAfter = Duration(hours: 6);

  /// Hours outside each day offered when they are first set (local time there); the weather counts only these.
  static const defaultOutdoorHours = (from: 8, to: 22);

  static const hoursPerDay = 24;

  /// Tags offered on every trip, as they are stored (shown with `tagLabel`); rules can use any other tag too.
  static const tags = [mountainsTag, beachTag, abroadTag, workTag];
  static const mountainsTag = "góry";
  static const beachTag = "plaża";
  static const abroadTag = "za granicą";
  static const workTag = "praca";

  /// Weather set by hand: the coldest and warmest temperature (°C) of each choice.
  static const manualWeather = {
    ManualWeather.hot: (min: 18.0, max: 30.0),
    ManualWeather.warm: (min: 12.0, max: 23.0),
    ManualWeather.cool: (min: 5.0, max: 14.0),
    ManualWeather.cold: (min: -2.0, max: 6.0),
    ManualWeather.frost: (min: -12.0, max: -1.0),
  };
}

/// Weather picked by hand when there is no forecast (or it is wrong).
enum ManualWeather { hot, warm, cool, cold, frost }
