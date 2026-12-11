import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../models/deadline_category_info.dart";
import "../utils/deadline_categories.dart";
import "settings_provider.dart";
import "sync_session_provider.dart";

part "deadline_categories_provider.g.dart";

/// The household's deadline categories in their order, hidden built-in ones last (`hidden`). Shared: the deadline
/// safe, the calendar, the inbox and the reminders show them.
@riverpod
Future<IList<DeadlineCategoryInfo>> deadlineCategories(Ref ref) async {
  // Built-in names follow the language.
  ref.watch(settingsProvider.select((settings) => settings.locale));
  final rows = await ref.watch(deadlineCategoryRowsProvider.future);
  final legacy = await ref.watch(legacyDeadlineRemindersProvider.future);
  return resolveDeadlineCategories(rows, legacy);
}

/// Stored categories: changes to built-in ones and the household's own ones.
@riverpod
Stream<IList<DeadlineCategory>> deadlineCategoryRows(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* DeadlineCategory.db.watch(session).map((rows) => rows.toIList());
}

/// Reminder days per type set before categories became editable; a category's own days win.
@riverpod
Stream<IList<DeadlineReminder>> legacyDeadlineReminders(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* DeadlineReminder.db.watch(session).map((rows) => rows.toIList());
}
