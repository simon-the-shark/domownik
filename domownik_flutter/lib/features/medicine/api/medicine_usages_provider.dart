import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "medicine_usages_provider.g.dart";

/// Every opened sensor, pen or box of a diabetes supply, newest first (part of the history for the doctor).
@riverpod
Stream<IList<MedicineUsage>> medicineUsages(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* MedicineUsage.db.watch(session, orderBy: (t) => t.usedOn).map((rows) => rows.reversed.toIList());
}
