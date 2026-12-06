import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "recurring_charges_provider.g.dart";

/// Rent, utilities and subscriptions, by day of the month.
@riverpod
Stream<IList<RecurringCharge>> recurringCharges(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* RecurringCharge.db.watch(session, orderBy: (t) => t.dayOfMonth).map((rows) => rows.toIList());
}
