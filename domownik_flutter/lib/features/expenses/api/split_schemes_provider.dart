import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";

part "split_schemes_provider.g.dart";

/// Saved ways of splitting ("Rossmann: kosmetyki osobno"), by name.
@riverpod
Stream<IList<SplitScheme>> splitSchemes(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* SplitScheme.db.watch(session, orderBy: (t) => t.name).map((rows) => rows.toIList());
}
