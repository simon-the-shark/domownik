import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "sync_session_provider.dart";

part "category_ratios_provider.g.dart";

/// Categories split differently from the household ratio (rent 50/50): person A's share in basis points.
/// When both persons set one offline, the newest row wins.
@riverpod
Stream<IMap<ExpenseCategory, int>> categoryRatios(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* CategoryRatio.db
      .watch(session, orderBy: (t) => t.createdAt)
      .map((rows) => {for (final row in rows) row.category: row.ratioA}.lock);
}
