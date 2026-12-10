import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/parse_id.dart";
import "../utils/packing.dart";
import "trips_provider.dart";

part "packing_provider.g.dart";

/// The household's packing rules: changes of built-in ones and own ones, shared and per person.
@riverpod
Stream<IList<PackingRule>> packingRules(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* PackingRule.db.watch(session, orderBy: (t) => t.updatedAt).map((rows) => rows.toIList());
}

/// The packing lists of the trip with [tripId] (one per person who wanted one) and the changes made on them.
@riverpod
Stream<({IList<TripList> lists, IList<TripItem> items})> tripPacking(Ref ref, String tripId) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final id = parseId(tripId);
  yield* TripList.db
      .watch(session, where: (t) => t.tripId.equals(id), orderBy: (t) => t.createdAt, alsoTriggerOnTables: [TripItem.t])
      .asyncMap((lists) async {
        final items = await TripItem.db.find(session, where: (t) => t.tripId.equals(id), orderBy: (t) => t.updatedAt);
        return (lists: lists.toIList(), items: items.toIList());
      });
}

/// The use and purchase history of the diabetes supplies: how fast each goes.
@riverpod
Stream<({IList<MedicineUsage> usages, IList<MedicinePurchase> purchases})> supplyHistory(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* MedicineUsage.db.watch(session, orderBy: (t) => t.usedOn, alsoTriggerOnTables: [MedicinePurchase.t]).asyncMap((
    usages,
  ) async {
    final purchases = await MedicinePurchase.db.find(session, orderBy: (t) => t.purchasedOn);
    return (usages: usages.toIList(), purchases: purchases.toIList());
  });
}

/// [memberId]'s packing list for the trip with [tripId], or null while they have none ("Spakuj mnie").
@riverpod
Future<List<PackingLine>?> packingList(Ref ref, String tripId, UuidValue memberId) async {
  final view = await ref.watch(tripProvider(tripId).future);
  if (view == null) return null;
  final packing = await ref.watch(tripPackingProvider(tripId).future);
  final list = packing.lists.where((list) => list.memberId == memberId).firstOrNull;
  if (list == null) return null;
  final rules = await ref.watch(packingRulesProvider.future);
  final medicines = await ref.watch(medicinesProvider.future);
  final history = await ref.watch(supplyHistoryProvider.future);
  return workOutPackingList((
    trip: view.trip,
    start: view.start,
    end: view.end,
    memberId: memberId,
    supplyReserve: list.supplyReserve,
    rules: rules,
    medicines: medicines,
    usages: history.usages,
    purchases: history.purchases,
    items: packing.items,
  ), builtInName);
}

/// A built-in rule's name in the app's language.
String builtInName(String key) => t.trips.builtIn[key] ?? key;
