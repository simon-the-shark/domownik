import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/reminder_config.dart";
import "sync_session_provider.dart";

part "deadline_reminders_provider.g.dart";

/// Days before a deadline to remind, per type: the household's own setting or [ReminderConfig.deadlineDaysBefore].
/// Shared by the reminders and the deadline safe's settings.
@riverpod
Stream<IMap<DeadlineType, IList<int>>> deadlineReminderDays(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* DeadlineReminder.db
      .watch(session)
      .map((rows) => {for (final type in DeadlineType.values) type: reminderDaysFor(type, rows)}.lock);
}

/// The days set for [type] in [rows], newest row winning, or the defaults.
IList<int> reminderDaysFor(DeadlineType type, Iterable<DeadlineReminder> rows) {
  final row = rows.where((row) => row.type == type).lastOrNull;
  if (row == null) return ReminderConfig.deadlineDaysBefore.lock;
  return parseReminderDays(row.daysBefore);
}

/// "30,7,1" → [30, 7, 1], largest first, without duplicates or junk.
IList<int> parseReminderDays(String value) => ({
  for (final part in value.split(","))
    if (int.tryParse(part.trim()) case final days? when days >= 0) days,
}.toList()..sort((a, b) => b.compareTo(a))).lock;
