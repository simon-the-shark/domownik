import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show ColumnOrderingOperations;

import "../../../config/trips_config.dart";
import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/store_changes.dart";
import "../../../utils/trip_detection.dart";
import "../models/rule_change.dart";
import "../models/trip_view.dart";
import "../utils/packing.dart";
import "../utils/trip_destination.dart";

part "trips_repository.g.dart";

/// What deleting a trip takes with it, so [TripsRepository.restore] can put it back.
typedef TripHistory = ({List<TripList> lists, List<TripItem> items});

/// Writes trips, packing lists, their changes and the packing rules. Reading goes through the providers in this folder.
@Riverpod(keepAlive: true)
class TripsRepository extends _$TripsRepository {
  @override
  void build() {}

  /// Plans a trip for a calendar event, or returns the one already planned for it. Null when the event is gone.
  Future<Trip?> fromEvent(UuidValue eventId) => writeInHousehold(ref, (session, transaction) async {
    // Looked up in the same transaction, so a double tap plans one trip.
    final existing = await Trip.db.findFirstRow(
      session,
      where: (t) => t.eventId.equals(eventId),
      transaction: transaction,
    );
    if (existing != null) return existing;
    final event = await CalendarEvent.db.findById(session, eventId, transaction: transaction);
    if (event == null) return null;
    final days = eventDays(event);
    return Trip.db.insertRow(
      session,
      Trip(
        title: event.title,
        startsOn: storeDay(days.start),
        endsOn: storeDay(days.end),
        destination: event.place,
        eventId: eventId,
        createdAt: clock.now().toUtc(),
      ),
      transaction: transaction,
    );
  });

  /// Inserts a new trip (no id) or stores what changed in an existing one since [before], the row it was made from.
  Future<Trip> save(Trip trip, {Trip? before}) => writeInHousehold(
    ref,
    (session, transaction) => trip.id == null
        ? Trip.db.insertRow(session, trip, transaction: transaction)
        : trip.storeChanges(session, since: before, transaction: transaction),
  );

  /// Changes what the trip is about. [change] gets the trip as it is stored now: the one on screen may be from before
  /// the last tap.
  Future<void> changeTrip(Trip trip, Trip Function(Trip stored) change) =>
      writeInHousehold(ref, (session, transaction) => trip.changeStored(session, change, transaction: transaction));

  /// Deletes the trip with its lists and their changes; [restore] puts everything back.
  Future<TripHistory> delete(Trip trip) => writeInHousehold(ref, (session, transaction) async {
    final lists = await TripList.db.find(session, where: (t) => t.tripId.equals(trip.id), transaction: transaction);
    final items = await TripItem.db.find(session, where: (t) => t.tripId.equals(trip.id), transaction: transaction);
    await TripItem.db.delete(session, items, transaction: transaction);
    await TripList.db.delete(session, lists, transaction: transaction);
    await Trip.db.deleteRow(session, trip, transaction: transaction);
    return (lists: lists, items: items);
  });

  Future<void> restore(Trip trip, TripHistory history) => writeInHousehold(ref, (session, transaction) async {
    await Trip.db.insertRow(session, trip, transaction: transaction);
    await TripList.db.insert(session, history.lists, transaction: transaction);
    await TripItem.db.insert(session, history.items, transaction: transaction);
  });

  /// Starts [memberId]'s packing list for [trip] ("Spakuj mnie") with the [medicines] they picked. Does nothing when
  /// they already have one.
  Future<void> startList(Trip trip, UuidValue memberId, {List<Medicine> medicines = const []}) => writeInHousehold(
    ref,
    (session, transaction) async {
      final existing = await TripList.db.findFirstRow(
        session,
        where: (t) => t.tripId.equals(trip.id) & t.memberId.equals(memberId),
        transaction: transaction,
      );
      if (existing != null) return;
      final now = clock.now().toUtc();
      await TripList.db.insertRow(
        session,
        TripList(tripId: trip.id!, memberId: memberId, supplyReserve: TripsConfig.defaultSupplyReserve, createdAt: now),
        transaction: transaction,
      );
      if (medicines.isEmpty) return;
      await TripItem.db.insert(session, [
        for (final medicine in medicines) _pickedItem(trip, memberId, medicine, now),
      ], transaction: transaction);
    },
  );

  /// Adds the picked [medicines] to [memberId]'s list of [trip]; one that was left out before is taken after all.
  Future<void> addMedicines(Trip trip, UuidValue memberId, List<Medicine> medicines) => writeInHousehold(ref, (
    session,
    transaction,
  ) async {
    final now = clock.now().toUtc();
    for (final medicine in medicines) {
      final item = await TripItem.db.findFirstRow(
        session,
        where: (t) =>
            t.tripId.equals(trip.id) & t.memberId.equals(memberId) & t.lineKey.equals(medicineLineKey(medicine.id!)),
        orderByList: (t) => [t.updatedAt.desc()],
        transaction: transaction,
      );
      if (item == null) {
        await TripItem.db.insertRow(session, _pickedItem(trip, memberId, medicine, now), transaction: transaction);
      } else {
        await item.changeStored(
          session,
          (stored) => stored.copyWith(skipped: false, packed: false, updatedAt: now),
          transaction: transaction,
        );
      }
    }
  });

  TripItem _pickedItem(Trip trip, UuidValue memberId, Medicine medicine, DateTime now) => TripItem(
    tripId: trip.id!,
    memberId: memberId,
    lineKey: medicineLineKey(medicine.id!),
    name: medicineTitle(medicine),
    category: PackingCategory.health,
    updatedAt: now,
  );

  /// Drops [memberId]'s packing list for [trip] with everything ticked or changed on it ("Nie pakuję się");
  /// [restore] puts it back.
  Future<TripHistory> cancelList(Trip trip, UuidValue memberId) => writeInHousehold(ref, (session, transaction) async {
    final lists = await TripList.db.find(
      session,
      where: (t) => t.tripId.equals(trip.id) & t.memberId.equals(memberId),
      transaction: transaction,
    );
    final items = await TripItem.db.find(
      session,
      where: (t) => t.tripId.equals(trip.id) & t.memberId.equals(memberId),
      transaction: transaction,
    );
    await TripItem.db.delete(session, items, transaction: transaction);
    await TripList.db.delete(session, lists, transaction: transaction);
    return (lists: lists, items: items);
  });

  /// Puts back a list dropped by [cancelList].
  Future<void> restoreList(TripHistory history) => writeInHousehold(ref, (session, transaction) async {
    await TripList.db.insert(session, history.lists, transaction: transaction);
    await TripItem.db.insert(session, history.items, transaction: transaction);
  });

  Future<void> setReserve(TripList list, double reserve) => writeInHousehold(
    ref,
    (session, transaction) =>
        list.changeStored(session, (stored) => stored.copyWith(supplyReserve: reserve), transaction: transaction),
  );

  /// Stores a change of [line] on [memberId]'s list of [trip]: packed, quantity typed by hand or left out.
  Future<void> changeLine(
    Trip trip,
    UuidValue memberId,
    PackingLine line, {
    bool? packed,
    int? quantity,
    bool? skipped,
  }) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    // The line the person sees may be older than its last change (an undo, two taps in a row).
    final item =
        line.item ??
        await TripItem.db.findFirstRow(
          session,
          where: (t) => t.tripId.equals(trip.id) & t.memberId.equals(memberId) & t.lineKey.equals(line.key),
          orderByList: (t) => [t.updatedAt.desc()],
          transaction: transaction,
        );
    if (item != null) {
      await item.changeStored(
        session,
        (stored) => stored.copyWith(
          packed: packed ?? stored.packed,
          quantity: quantity ?? stored.quantity,
          skipped: skipped ?? stored.skipped,
          updatedAt: now,
        ),
        transaction: transaction,
      );
      return;
    }
    await TripItem.db.insertRow(
      session,
      TripItem(
        tripId: trip.id!,
        memberId: memberId,
        lineKey: line.key,
        quantity: quantity,
        packed: packed ?? false,
        skipped: skipped ?? false,
        updatedAt: now,
      ),
      transaction: transaction,
    );
  });

  /// Back to the worked-out quantity of a line changed by hand.
  Future<void> resetQuantity(TripItem item) => writeInHousehold(
    ref,
    (session, transaction) => item.changeStored(
      session,
      (stored) => stored.copyWith(updatedAt: clock.now().toUtc())..quantity = null,
      transaction: transaction,
    ),
  );

  /// Adds an item by hand to [memberId]'s list of [trip].
  Future<TripItem> addItem(Trip trip, UuidValue memberId, String name, PackingCategory category, int quantity) =>
      writeInHousehold(
        ref,
        (session, transaction) => TripItem.db.insertRow(
          session,
          TripItem(
            tripId: trip.id!,
            memberId: memberId,
            name: name.trim(),
            category: category,
            quantity: quantity,
            updatedAt: clock.now().toUtc(),
          ),
          transaction: transaction,
        ),
      );

  Future<void> deleteItem(TripItem item) =>
      writeInHousehold(ref, (session, transaction) => TripItem.db.deleteRow(session, item, transaction: transaction));

  Future<void> restoreItem(TripItem item) =>
      writeInHousehold(ref, (session, transaction) => TripItem.db.insertRow(session, item, transaction: transaction));

  /// Inserts a new packing rule (no id) or stores what changed in an existing one since [before], the row it was made
  /// from.
  Future<PackingRule> saveRule(PackingRule rule, {PackingRule? before}) =>
      writeInHousehold(ref, (session, transaction) {
        final row = rule.copyWith(updatedAt: clock.now().toUtc());
        return rule.id == null
            ? PackingRule.db.insertRow(session, row, transaction: transaction)
            : row.storeChanges(session, since: before, transaction: transaction);
      });

  /// Stores the [changes] picked from the assistant's proposal, all or none; returns the stored rows in their order.
  Future<List<PackingRule>> applyRuleChanges(List<RuleChange> changes) =>
      writeInHousehold(ref, (session, transaction) async {
        final now = clock.now().toUtc();
        return [
          for (final RuleChange(:before, :after) in changes)
            if (after.id == null)
              await PackingRule.db.insertRow(session, after.copyWith(updatedAt: now), transaction: transaction)
            else
              await after.copyWith(updatedAt: now).storeChanges(session, since: before?.rule, transaction: transaction),
        ];
      });

  /// Takes back [applyRuleChanges]: a row it added goes away, a changed one gets its old values back.
  Future<void> undoRuleChanges(List<RuleChange> changes, List<PackingRule> saved) =>
      writeInHousehold(ref, (session, transaction) async {
        final now = clock.now().toUtc();
        for (final (index, RuleChange(:before, :after)) in changes.indexed) {
          final row = saved[index];
          if (after.id == null) {
            await PackingRule.db.deleteRow(session, row, transaction: transaction);
          } else if (before != null) {
            await before.rule.copyWith(updatedAt: now).storeChanges(session, since: row, transaction: transaction);
          }
        }
      });

  /// Deletes a rule row: an own rule goes away, a change of a built-in one goes back to the built-in rule.
  Future<void> deleteRule(PackingRule rule) => writeInHousehold(
    ref,
    (session, transaction) => PackingRule.db.deleteRow(session, rule, transaction: transaction),
  );

  Future<void> restoreRule(PackingRule rule) => writeInHousehold(
    ref,
    (session, transaction) => PackingRule.db.insertRow(session, rule, transaction: transaction),
  );

  /// Asks the server for the weather at the trip's destination and keeps it on the trip, so both of you see it offline.
  /// Weather set by hand is left alone unless [force]. Throws when offline or the place is unknown.
  Future<void> refreshWeather(TripView view, {bool force = false}) async {
    final trip = view.trip;
    final destination = tripDestination(view);
    if (destination == null) return;
    if (!force && trip.weatherSource == TripWeatherSource.manual) return;
    final weather = await ref
        .read(serverpodClientProvider)
        .weather
        .forTrip(destination, storeDay(view.start), storeDay(view.end), trip.outdoorFrom, trip.outdoorTo);
    final session = await ref.read(syncSessionProvider.future);
    // The call can take a while: weather set by hand meanwhile stays, and an answer for another place, other days or
    // other hours is out of date.
    final stored = await Trip.db.findById(session, trip.id!);
    if (stored == null || (!force && stored.weatherSource == TripWeatherSource.manual)) return;
    final sameHours = stored.outdoorFrom == trip.outdoorFrom && stored.outdoorTo == trip.outdoorTo;
    if (!sameHours) return;
    final eventId = stored.eventId;
    final now = tripView(stored, eventId == null ? null : await CalendarEvent.db.findById(session, eventId));
    if (tripDestination(now) != destination || now.start != view.start || now.end != view.end) return;
    await save(
      stored.copyWith(
        weatherSource: weather.source,
        minTemp: weather.minTemp,
        maxTemp: weather.maxTemp,
        rainDays: weather.rainDays,
        snowDays: weather.snowDays,
        weatherDays: weather.days,
        weatherPlace: weather.place,
        weatherUpdatedAt: clock.now().toUtc(),
      ),
      before: stored,
    );
  }

  /// Fetches the weather when it is missing or old, or right away when the place, days or hours [changed]; quietly
  /// keeps what is there when offline.
  Future<void> refreshWeatherIfStale(TripView view, {bool changed = false}) async {
    final trip = view.trip;
    if (trip.weatherSource == TripWeatherSource.manual || view.end.isBefore(today())) return;
    final updated = trip.weatherUpdatedAt;
    final fresh = updated != null && clock.now().difference(updated) < TripsConfig.weatherStaleAfter;
    if (fresh && !changed) return;
    try {
      await refreshWeather(view);
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Trip weather not refreshed", e, stackTrace);
    }
  }

  /// Sets the hours spent outside each day (null for the whole day) and fetches the weather for them; quietly keeps
  /// the old weather when offline.
  Future<void> setOutdoorHours(TripView view, ({int from, int to})? hours) async {
    final trip = await save(
      view.trip.copyWith(outdoorFrom: hours?.from, outdoorTo: hours?.to),
      before: view.trip,
    );
    // New hours make the stored weather stale, like a new place.
    await refreshWeatherIfStale((trip: trip, start: view.start, end: view.end, event: view.event), changed: true);
  }

  /// Weather picked by hand: [weather] sets the temperatures, [rain] and [snow] the days with them.
  Future<void> setManualWeather(Trip trip, ManualWeather weather, {required bool rain, required bool snow}) {
    final temps = TripsConfig.manualWeather[weather]!;
    return save(
      trip.copyWith(
        weatherSource: TripWeatherSource.manual,
        minTemp: temps.min,
        maxTemp: temps.max,
        rainDays: rain ? 1 : 0,
        snowDays: snow ? 1 : 0,
        weatherUpdatedAt: clock.now().toUtc(),
      )..weatherDays = null,
      before: trip,
    );
  }
}
