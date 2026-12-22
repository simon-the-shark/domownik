import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../core/notifications.dart";
import "../i18n/strings.g.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "partner_notices_provider.g.dart";

/// Tells this phone when someone else in the household adds a task to its owner's list or asks to change one (spec: "dostaje
/// powiadomienie"). Notices come for what syncs in while the app runs; there is no server push yet. Returns how
/// many notices were shown.
@Riverpod(keepAlive: true)
Stream<int> partnerNotices(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final household = await ref.watch(householdStateProvider.future);
  final me = household.me?.id;
  if (me == null || household.others.isEmpty) return;
  final notifications = ref.read(appNotificationsProvider);
  final since = clock.now().toUtc();
  final shown = <UuidValue>{};
  yield* Task.db.watch(session, alsoTriggerOnTables: [TaskSuggestion.t]).asyncMap((tasks) async {
    // Read now, not when the stream starts: the language can change meanwhile.
    final r = t.reminders;
    final mine = {
      for (final task in tasks)
        if (task.ownerId == me && task.id != null) task.id!: task,
    };
    for (final task in mine.values) {
      final author = task.createdBy == me ? null : household.memberById(task.createdBy);
      if (author != null && task.createdAt.isAfter(since) && task.doneAt == null && shown.add(task.id!)) {
        await notifications.showNow(r.taskForYou(name: author.name), task.title);
      }
    }
    final requests = await TaskSuggestion.db.find(
      session,
      where: (t) => t.resolvedAt.equals(null) & (t.createdAt > since),
    );
    for (final request in requests) {
      final task = mine[request.taskId];
      final author = request.requestedBy == me ? null : household.memberById(request.requestedBy);
      if (task == null || author == null || !shown.add(request.id!)) continue;
      final title = switch (request.kind) {
        TaskSuggestionKind.complete => r.suggestion.complete(name: author.name),
        TaskSuggestionKind.delete => r.suggestion.delete(name: author.name),
        TaskSuggestionKind.moveToShared => r.suggestion.moveToShared(name: author.name),
      };
      await notifications.showNow(title, task.title);
    }
    return shown.length;
  });
}
