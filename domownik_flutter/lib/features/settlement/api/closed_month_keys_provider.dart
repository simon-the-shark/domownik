import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";
import "../../../utils/settlement_correction.dart";

part "closed_month_keys_provider.g.dart";

/// The closed months ("2026-11").
@riverpod
Stream<ISet<String>> closedMonthKeys(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Settlement.db
      .watch(session)
      .map((rows) => {for (final settlement in closedMonths(rows)) settlement.month}.lock);
}
