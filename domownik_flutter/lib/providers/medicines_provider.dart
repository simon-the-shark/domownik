import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/medicine_stock.dart";
import "sync_session_provider.dart";

part "medicines_provider.g.dart";

/// Everything in the medicine cabinet, by name, with what is in stock now ([withCurrentStock]). Shared so Dziś can show the next purchase and expiring medicines.
@riverpod
Stream<IList<Medicine>> medicines(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Medicine.db
      .watch(session, orderBy: (t) => t.name, alsoTriggerOnTables: [MedicinePurchase.t, MedicineUsage.t])
      .asyncMap((rows) async => (await withCurrentStock(session, rows)).toIList());
}
