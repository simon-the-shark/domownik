import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "sync_session_provider.dart";

part "active_deadlines_provider.g.dart";

/// Deadlines not yet dealt with, soonest first. Shared so the calendar ("Dom") and Dziś can show them.
@riverpod
Stream<IList<Deadline>> activeDeadlines(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Deadline.db
      .watch(session, where: (t) => t.doneAt.equals(null), orderBy: (t) => t.dueOn)
      .map((rows) => rows.toIList());
}
