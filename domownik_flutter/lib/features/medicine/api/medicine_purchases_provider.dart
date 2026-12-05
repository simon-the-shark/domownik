import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "medicine_purchases_provider.g.dart";

/// Every purchase of a diabetes supply, newest first (the history for the doctor).
@riverpod
Stream<IList<MedicinePurchase>> medicinePurchases(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* MedicinePurchase.db.watch(session, orderBy: (t) => t.purchasedOn).map((rows) => rows.reversed.toIList());
}
