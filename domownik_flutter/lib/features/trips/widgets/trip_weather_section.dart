import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/trips_repository.dart";
import "../models/trip_view.dart";
import "../utils/packing.dart";
import "manual_weather_sheet.dart";
import "outdoor_hours_sheet.dart";
import "weather_card.dart";

/// The trip's weather with what can be done about it: fetching it again, typing it in, setting the hours outside.
class TripWeatherSection extends HookConsumerWidget {
  const TripWeatherSection({required this.view, required this.destination, super.key});

  final TripView view;

  /// Where the weather is fetched for; null when the trip has no place.
  final String? destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final trip = view.trip;
    final loadingWeather = useState(false);
    final repository = ref.watch(tripsRepositoryProvider.notifier);

    Future<void> refreshWeather() async {
      loadingWeather.value = true;
      try {
        await repository.refreshWeather(view, force: true);
      } on WebFetchException catch (e) {
        if (context.mounted) {
          showUndoSnackbar(
            context,
            message: e.reason == WebFetchError.notFound
                ? t.trips.weather.notFound(place: destination ?? "")
                : t.trips.weather.failed,
          );
        }
      } on Exception {
        if (context.mounted) showUndoSnackbar(context, message: t.trips.weather.failed);
      } finally {
        if (context.mounted) loadingWeather.value = false;
      }
    }

    void setWeather() => unawaited(
      showAppSheet<void>(
        context,
        title: t.trips.weather.manualTitle,
        builder: (_) => ManualWeatherSheet(
          onSave: (weather, {required rain, required snow}) =>
              unawaited(repository.setManualWeather(trip, weather, rain: rain, snow: snow)),
        ),
      ),
    );

    void setOutdoorHours() => unawaited(
      showAppSheet<void>(
        context,
        title: t.trips.outdoor.title,
        builder: (_) => OutdoorHoursSheet(
          from: trip.outdoorFrom,
          to: trip.outdoorTo,
          onSave: (hours) => unawaited(repository.setOutdoorHours(view, hours)),
        ),
      ),
    );

    return WeatherCard(
      trip: trip,
      days: tripDayCount(view.start, view.end),
      loading: loadingWeather.value,
      onRefresh: destination == null ? null : () => unawaited(refreshWeather()),
      onSetManually: setWeather,
      onOutdoorHours: setOutdoorHours,
    );
  }
}
