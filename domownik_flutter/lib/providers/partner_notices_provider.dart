import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/foundation.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/partner_notices_config.dart";
import "../core/notifications.dart";
import "../i18n/strings.g.dart";
import "../utils/next_due.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "partner_notices_provider.g.dart";

/// Tells this phone when someone else in the household adds a task to its owner's list or asks to change one (spec:
/// "dostaje powiadomienie"). Notices come once the change syncs in, also for what was added while the app was closed;
/// there is no server push yet. Returns how many notices were shown.
@Riverpod(keepAlive: true)
Stream<int> partnerNotices(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final household = await ref.watch(householdStateProvider.future);
  final me = household.me?.id;
  if (me == null || household.others.isEmpty) return;
  final notifications = ref.read(appNotificationsProvider);
  final prefs = await SharedPreferences.getInstance();
  final sinceKey = "${PartnerNoticesConfig.sinceKey}$me";
  final seenKey = "${PartnerNoticesConfig.seenKey}$me";
  final start = clock.now().toUtc();
  final stored = DateTime.tryParse(prefs.getString(sinceKey) ?? "");
  // The first time on this phone nothing that is there already is news.
  if (stored == null) await prefs.setString(sinceKey, start.toIso8601String());
  final oldest = start.subtract(PartnerNoticesConfig.window);
  final since = stored == null ? start : (stored.isAfter(oldest) ? stored : oldest);
  final seen = {...?prefs.getStringList(seenKey)};
  var shown = 0;
  yield* Task.db.watch(session, alsoTriggerOnTables: [TaskSuggestion.t]).asyncMap((tasks) async {
    // Read now, not when the stream starts: the language can change meanwhile.
    final r = t.reminders;
    final before = {...seen};
    final added = tasks.where((task) => task.createdAt.isAfter(since)).toList();
    // A repeating task coming back is not a new one.
    final followUps = {
      for (final task in tasks)
        if (task.repeat != TaskRepeat.none) nextRowId(task.id!),
    };
    for (final task in added) {
      // Every new task counts as seen, wherever it is: one I take from the shared list later is no news to me.
      if (!seen.add(task.id!.uuid)) continue;
      final author = task.createdBy == me ? null : household.memberById(task.createdBy);
      if (task.ownerId != me || author == null || task.doneAt != null || followUps.contains(task.id)) continue;
      shown++;
      await notifications.showNow(r.taskForYou(name: author.name), task.title);
    }
    final mine = {
      for (final task in tasks)
        if (task.ownerId == me && task.id != null) task.id!: task,
    };
    final requests = await TaskSuggestion.db.find(
      session,
      where: (t) => t.resolvedAt.equals(null) & (t.createdAt > since),
    );
    for (final request in requests) {
      final task = mine[request.taskId];
      final author = request.requestedBy == me ? null : household.memberById(request.requestedBy);
      if (task == null || author == null || !seen.add(request.id!.uuid)) continue;
      final title = switch (request.kind) {
        TaskSuggestionKind.complete => r.suggestion.complete(name: author.name),
        TaskSuggestionKind.delete => r.suggestion.delete(name: author.name),
        TaskSuggestionKind.moveToShared => r.suggestion.moveToShared(name: author.name),
      };
      shown++;
      await notifications.showNow(title, task.title);
    }
    // Only what could still come up as new is remembered.
    seen.retainAll({for (final task in added) task.id!.uuid, for (final request in requests) request.id!.uuid});
    if (!setEquals(seen, before)) await prefs.setStringList(seenKey, seen.toList());
    return shown;
  });
}
