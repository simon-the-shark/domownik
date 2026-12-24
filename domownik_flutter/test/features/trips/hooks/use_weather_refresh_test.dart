import "package:domownik/features/trips/api/trips_repository.dart";
import "package:domownik/features/trips/hooks/use_weather_refresh.dart";
import "package:domownik/features/trips/models/trip_view.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/pump_app.dart";

class _Repository extends TripsRepository {
  final asked = <(DateTime, bool)>[];

  @override
  Future<void> refreshWeatherIfStale(TripView view, {bool changed = false}) async => asked.add((view.start, changed));
}

void main() {
  testWidgets("weather is asked for again when the days of the open trip move", (tester) async {
    final repository = _Repository();
    final trip = Trip(
      id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
      title: "Mazury",
      destination: "Mikołajki",
      startsOn: DateTime.utc(2027, 1, 2),
      endsOn: DateTime.utc(2027, 1, 6),
      createdAt: DateTime.utc(2026),
    );
    Future<void> show(DateTime start) => pumpApp(
      tester,
      HookConsumer(
        builder: (context, ref, _) {
          useWeatherRefresh((
            trip: trip,
            start: start,
            end: start.add(const Duration(days: 4)),
            event: null,
          ), ref.watch(tripsRepositoryProvider.notifier));
          return const SizedBox();
        },
      ),
      overrides: [tripsRepositoryProvider.overrideWith(() => repository)],
    );

    await show(DateTime(2027, 1, 2));
    await tester.pump();
    await show(DateTime(2027, 1, 2));
    await tester.pump();
    expect(repository.asked, [(DateTime(2027, 1, 2), false)]);

    await show(DateTime(2027, 7, 2));
    await tester.pump();
    expect(repository.asked.last, (DateTime(2027, 7, 2), true));
    expect(repository.asked, hasLength(2));
  });
}
