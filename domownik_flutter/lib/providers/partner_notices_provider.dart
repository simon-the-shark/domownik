import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../core/notifications.dart";
import "../i18n/strings.g.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "partner_notices_provider.g.dart";

/// Tells this phone when the other person adds a task to its owner's list or asks to change one (spec: "dostaje
/// powiadomienie"). Notices come for what syncs in while the app runs; there is no server push yet. Returns how
/// many notices were shown.
@Riverpod(keepAlive: true)
Stream<int> partnerNotices(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final household = await ref.watch(householdStateProvider.future);
  final me = household.me?.id;
  final partner = household.partner;
  if (me == null || partner == null) return;
  final notifications = ref.read(appNotificationsProvider);
  final since = clock.now().toUtc();
  final shown = <UuidValue>{};
  final r = t.reminders;
  yield* Task.db.watch(session, alsoTriggerOnTables: [TaskSuggestion.t]).asyncMap((tasks) async {
    final mine = {
      for (final task in tasks)
        if (task.ownerId == me && task.id != null) task.id!: task,
    };
    for (final task in mine.values) {
      final fromPartner = task.createdBy == partner.id && task.createdAt.isAfter(since);
      if (fromPartner && task.doneAt == null && shown.add(task.id!)) {
        await notifications.showNow(r.taskForYou(name: partner.name), task.title);
      }
    }
    final requests = await TaskSuggestion.db.find(
      session,
      where: (t) => t.resolvedAt.equals(null) & (t.createdAt > since),
    );
    for (final request in requests) {
      final task = mine[request.taskId];
      if (task == null || request.requestedBy != partner.id || !shown.add(request.id!)) continue;
      final title = switch (request.kind) {
        TaskSuggestionKind.complete => r.suggestion.complete(name: partner.name),
        TaskSuggestionKind.delete => r.suggestion.delete(name: partner.name),
        TaskSuggestionKind.moveToShared => r.suggestion.moveToShared(name: partner.name),
      };
      await notifications.showNow(title, task.title);
    }
    return shown.length;
  });
}
