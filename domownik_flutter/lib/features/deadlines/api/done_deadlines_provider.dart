import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../../../providers/sync_session_provider.dart";

part "done_deadlines_provider.g.dart";

/// Deadlines dealt with, the latest first: their notes and files stay to look up, and one can be put back.
@riverpod
Stream<IList<Deadline>> doneDeadlines(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Deadline.db
      .watch(session, where: (t) => t.doneAt.notEquals(null), orderByList: (t) => [t.doneAt.desc()])
      .map((rows) => rows.toIList());
}
