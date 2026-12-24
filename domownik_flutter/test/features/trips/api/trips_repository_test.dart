import "dart:async";

import "package:clock/clock.dart";
import "package:domownik/config/trips_config.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/features/trips/api/packing_provider.dart";
import "package:domownik/features/trips/api/trips_provider.dart";
import "package:domownik/features/trips/api/trips_repository.dart";
import "package:domownik/features/trips/providers/dismissed_suggestions_provider.dart";
import "package:domownik/features/trips/utils/packing.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:hooks_riverpod/misc.dart" show ProviderListenable;
import "package:shared_preferences/shared_preferences.dart";

import "../../../testing/create_container.dart";
import "../../../testing/eventually.dart";
import "../../../testing/fake_household.dart";

/// Answers with the forecast after [meanwhile], what happens on the phone during the call.
class _Weather extends EndpointWeather {
  _Weather(super.caller);

  Future<void> Function() meanwhile = () async {};

  @override
  Future<TripWeather> forTrip(
    String destination,
    DateTime startsOn,
    DateTime endsOn, [
    int? outdoorFrom,
    int? outdoorTo,
  ]) async {
    await meanwhile();
    return TripWeather(
      source: TripWeatherSource.forecast,
      place: destination,
      minTemp: 1,
      maxTemp: 5,
      rainDays: 2,
      snowDays: 0,
      days: 3,
    );
  }
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _weather = _Weather(this);
  }

  late final _Weather _weather;

  @override
  _Weather get weather => _weather;
}

void main() {
  test("a forecast does not replace weather set by hand while it was being fetched", () async {
    final fake = await FakeHousehold.create();
    final client = _Client();
    addTearDown(client.close);
    final container = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    );
    final repository = container.read(tripsRepositoryProvider.notifier);
    final trip = await repository.save(
      Trip(
        title: "Tatry",
        destination: "Zakopane",
        startsOn: DateTime.utc(2027, 1, 10),
        endsOn: DateTime.utc(2027, 1, 12),
        createdAt: clock.now().toUtc(),
      ),
    );
    final view = (trip: trip, start: DateTime(2027, 1, 10), end: DateTime(2027, 1, 12), event: null);
    Future<Trip> stored() async => (await Trip.db.findById(fake.session, trip.id!))!;

    await repository.refreshWeather(view);
    expect((await stored()).weatherSource, TripWeatherSource.forecast);

    client.weather.meanwhile = () =>
        repository.setManualWeather(trip, TripsConfig.manualWeather.keys.first, rain: false, snow: true);
    await repository.refreshWeather(view);
    expect((await stored()).weatherSource, TripWeatherSource.manual);
    expect((await stored()).snowDays, 1);

    // Asked for on purpose, the forecast wins.
    await repository.refreshWeather(view, force: true);
    expect((await stored()).weatherSource, TripWeatherSource.forecast);
  });

  test("two taps on a suggested event plan one trip", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(tripsRepositoryProvider.notifier);
    final event = await CalendarEvent.db.insertRow(
      fake.session,
      CalendarEvent(
        title: "Tatry",
        startsAt: DateTime.utc(2027, 1, 10),
        endsAt: DateTime.utc(2027, 1, 12),
        allDay: true,
        place: "Zakopane",
        createdAt: DateTime.utc(2026),
      ),
    );

    final trips = await Future.wait([repository.fromEvent(event.id!), repository.fromEvent(event.id!)]);
    final stored = (await Trip.db.find(fake.session)).single;
    expect(trips.map((trip) => trip?.id), [stored.id, stored.id]);
    expect((stored.title, stored.destination, stored.endsOn), ("Tatry", "Zakopane", DateTime.utc(2027, 1, 12)));
  });

  test("tags tapped quickly one after another are all kept", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(tripsRepositoryProvider.notifier);
    // Every tap starts from the trip on screen, which has not followed the last one yet.
    final trip = await repository.save(
      Trip(
        title: "Tatry",
        startsOn: DateTime.utc(2027, 1, 10),
        endsOn: DateTime.utc(2027, 1, 12),
        createdAt: DateTime.utc(2026),
      ),
    );
    Future<Trip> stored() async => (await Trip.db.findById(fake.session, trip.id!))!;

    await repository.changeTrip(trip, (stored) => withTagToggled(stored, "góry"));
    await repository.changeTrip(trip, (stored) => withTagToggled(stored, "praca"));
    expect(tripTags(await stored()), ["góry", "praca"]);
    await repository.changeTrip(trip, (stored) => withTagToggled(stored, "Góry"));
    await repository.changeTrip(trip, (stored) => withTagToggled(stored, "praca"));
    expect((await stored()).tags, isNull);
  });

  test("each person packs on their own: a list starts on demand and keeps its changes", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(tripsRepositoryProvider.notifier);

    final today = clock.now();
    final trip = await repository.save(
      Trip(
        title: "Mazury",
        startsOn: DateTime.utc(today.year, today.month, today.day).add(const Duration(days: 10)),
        endsOn: DateTime.utc(today.year, today.month, today.day).add(const Duration(days: 14)),
        createdAt: clock.now().toUtc(),
      ),
    );
    final tripId = trip.id!.toString();
    final mine = packingListProvider(tripId, fake.me.id!);
    final partners = packingListProvider(tripId, fake.partner.id!);
    container
      ..listen(mine, (_, _) {})
      ..listen(partners, (_, _) {});

    expect(await container.read(mine.future), isNull);

    await repository.startList(trip, fake.me.id!);
    await repository.startList(trip, fake.me.id!);
    expect(await TripList.db.count(fake.session), 1);

    final lines = await _until(container, mine, (lines) => lines != null && lines.isNotEmpty);
    expect(lines, isNotEmpty);
    expect(await container.read(partners.future), isNull);

    final underwear = lines!.firstWhere((line) => line.key == "rule:underwear");
    expect(underwear.quantity, 6, reason: "5 days + 1 spare");

    await repository.changeLine(trip, fake.me.id!, underwear, quantity: 3, packed: true);
    final afterChange = await _until(container, mine, (lines) => lines?.any((line) => line.packed) ?? false);
    final changed = afterChange!.firstWhere((line) => line.key == "rule:underwear");
    expect(changed.quantity, 3);
    expect(changed.packed, isTrue);
    expect(changed.changed, isTrue);

    await repository.resetQuantity(changed.item!);
    final afterReset = await _until(container, mine, (lines) => !(lines?.any((line) => line.changed) ?? true));
    expect(afterReset!.firstWhere((line) => line.key == "rule:underwear").quantity, 6);

    // Swiped away and undone, with the line as the screen had it before either.
    final socks = afterReset.firstWhere((line) => line.key == "rule:socks");
    for (final line in [socks, afterReset.firstWhere((line) => line.key == "rule:underwear")]) {
      await repository.changeLine(trip, fake.me.id!, line, skipped: true);
      await repository.changeLine(trip, fake.me.id!, line, skipped: false);
    }
    final items = await TripItem.db.find(fake.session);
    expect(items.map((item) => (item.lineKey, item.skipped)), {("rule:underwear", false), ("rule:socks", false)});
    await TripItem.db.deleteWhere(fake.session, where: (t) => t.lineKey.equals("rule:socks"));

    final history = await repository.delete(trip);
    expect(history.lists, hasLength(1));
    expect(await TripItem.db.count(fake.session), 0);
    await repository.restore(trip, history);
    expect(await TripList.db.count(fake.session), 1);
    expect(await TripItem.db.count(fake.session), 1);

    // "Nie pakuję się": my list and its changes go, the partner's would stay; undo brings them back.
    final cancelled = await repository.cancelList(trip, fake.me.id!);
    expect(await _until(container, mine, (lines) => lines == null), isNull);
    expect(await TripList.db.count(fake.session), 0);
    await repository.restoreList(cancelled);
    expect(await TripList.db.count(fake.session), 1);
    expect(await TripItem.db.count(fake.session), 1);
  });

  test("a list starts with the medicines picked for it, once", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(tripsRepositoryProvider.notifier);
    final now = clock.now().toUtc();
    final trip = await repository.save(
      Trip(title: "Mazury", startsOn: DateTime.utc(2027), endsOn: DateTime.utc(2027, 1, 3), createdAt: now),
    );
    final medicine = await Medicine.db.insertRow(
      fake.session,
      Medicine(name: "Apap", strength: "500 mg", kind: MedicineKind.medicine, createdAt: now),
    );
    final mine = packingListProvider(trip.id!.toString(), fake.me.id!);

    await repository.startList(trip, fake.me.id!, medicines: [medicine]);
    await repository.startList(trip, fake.me.id!, medicines: [medicine]);
    expect(await TripItem.db.count(fake.session), 1);

    PackingLine? picked(List<PackingLine>? lines) =>
        lines?.where((line) => line.key == medicineLineKey(medicine.id!)).firstOrNull;
    final line = picked(await _until(container, mine, (lines) => picked(lines) != null))!;
    expect(line.name, "Apap 500 mg");

    // Ticking it changes the stored pick instead of adding another row.
    await repository.changeLine(trip, fake.me.id!, line, packed: true);
    await _until(container, mine, (lines) => picked(lines)?.packed ?? false);
    expect(await TripItem.db.count(fake.session), 1);

    // Left out, then added again together with one that was not on the list yet.
    await repository.changeLine(trip, fake.me.id!, line, skipped: true);
    final other = await Medicine.db.insertRow(
      fake.session,
      Medicine(name: "Smecta", kind: MedicineKind.medicine, createdAt: now),
    );
    await repository.addMedicines(trip, fake.me.id!, [medicine, other]);
    final items = await TripItem.db.find(fake.session);
    expect(items.map((item) => (item.name, item.skipped, item.packed)), {
      ("Apap 500 mg", false, false),
      ("Smecta", false, false),
    });
  });

  test("weather fetched for days that changed meanwhile is dropped", () async {
    final fake = await FakeHousehold.create();
    final client = _Client();
    addTearDown(client.close);
    final repository = createContainer(
      overrides: [...fake.overrides, serverpodClientProvider.overrideWithValue(client)],
    ).read(tripsRepositoryProvider.notifier);
    final trip = await repository.save(
      Trip(
        title: "Tatry",
        destination: "Zakopane",
        startsOn: DateTime.utc(2027, 1, 10),
        endsOn: DateTime.utc(2027, 1, 12),
        createdAt: DateTime.utc(2026),
      ),
    );
    client.weather.meanwhile = () => repository.save(
      trip.copyWith(startsOn: DateTime.utc(2027, 7, 10), endsOn: DateTime.utc(2027, 7, 12)),
      before: trip,
    );
    await repository.refreshWeather((
      trip: trip,
      start: DateTime(2027, 1, 10),
      end: DateTime(2027, 1, 12),
      event: null,
    ));
    expect((await Trip.db.findById(fake.session, trip.id!))!.weatherSource, isNull);
  });

  test("an event said not to be a trip leaves the suggestions until that is taken back", () async {
    SharedPreferences.setMockInitialValues({});
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final day = clock.now().add(const Duration(days: 5));
    final event = await CalendarEvent.db.insertRow(
      fake.session,
      CalendarEvent(
        title: "Goście",
        startsAt: DateTime.utc(day.year, day.month, day.day),
        endsAt: DateTime.utc(day.year, day.month, day.day + 2),
        allDay: true,
        createdAt: DateTime.utc(2026),
      ),
    );
    container.listen(tripSuggestionsProvider, (_, _) {});
    Future<void> suggested(int count) =>
        eventually(() => expect(container.read(tripSuggestionsProvider).value, hasLength(count)));

    await suggested(1);
    final dismissed = container.read(dismissedSuggestionsProvider.notifier);
    await dismissed.dismiss(event.id.toString());
    await suggested(0);
    await dismissed.restore(event.id.toString());
    await suggested(1);
  });
}

/// The first value of [provider] that passes [test]: the local database tells watchers about a write a moment later.
Future<List<PackingLine>?> _until(
  ProviderContainer container,
  ProviderListenable<AsyncValue<List<PackingLine>?>> provider,
  bool Function(List<PackingLine>? lines) test,
) {
  final done = Completer<List<PackingLine>?>();
  final subscription = container.listen(provider, (_, next) {
    if (next case AsyncData(:final value) when test(value) && !done.isCompleted) done.complete(value);
  }, fireImmediately: true);
  return done.future.timeout(const Duration(seconds: 5)).whenComplete(subscription.close);
}
