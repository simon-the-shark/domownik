import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "settlement_provider.g.dart";

/// The closed settlement of a month ("2026-11"), or null while it is open.
@riverpod
Stream<Settlement?> monthSettlement(Ref ref, String month) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Settlement.db.watch(session, where: (t) => t.month.equals(month)).map((rows) => rows.firstOrNull);
}
