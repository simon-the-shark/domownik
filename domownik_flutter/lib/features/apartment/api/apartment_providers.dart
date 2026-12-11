import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "apartment_providers.g.dart";

/// The settlement accounts with the manager, as the server last wrote them from ToMojDom.
@riverpod
Stream<IList<ApartmentBalance>> apartmentBalances(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* ApartmentBalance.db.watch(session, orderBy: (t) => t.accountKey).map((rows) => rows.toIList());
}

/// Ledger lines and the parts of the current charge, the newest month first.
@riverpod
Stream<IList<ApartmentEntry>> apartmentEntries(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* ApartmentEntry.db.watch(session, orderBy: (t) => t.month).map((rows) => rows.reversed.toIList());
}

/// Resolutions, announcements and meetings, the newest first.
@riverpod
Stream<IList<ApartmentNotice>> apartmentNotices(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* ApartmentNotice.db.watch(session, orderBy: (t) => t.createdAt).map((rows) => rows.reversed.toIList());
}
