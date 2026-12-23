import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../config/reminder_config.dart";
import "../models/deadline_category_info.dart";
import "blank_to_null.dart";
import "deadline_labels.dart";
import "stable_sorted.dart";

/// The household's deadline categories in their order, hidden built-in ones last: the built-in categories with the
/// household's changes from [rows], then its own ones. [legacyReminders] are reminder days set before categories
/// became editable, used for built-in categories without their own.
IList<DeadlineCategoryInfo> resolveDeadlineCategories(
  Iterable<DeadlineCategory> rows,
  Iterable<DeadlineReminder> legacyReminders,
) {
  final sorted = rows.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final changes = <DeadlineType, DeadlineCategory>{
    for (final row in sorted)
      if (row.kind case final kind?) canonicalDeadlineKind(kind): row,
  };
  IList<int>? days(String? stored) => stored == null ? null : parseReminderDays(stored);

  final builtIn = [
    for (final (index, kind) in builtInDeadlineKinds.indexed)
      (
        position: changes[kind]?.position ?? index,
        category: DeadlineCategoryInfo(
          kind: kind,
          row: changes[kind],
          name: changes[kind]?.name?.blankToNull ?? deadlineTypeName(kind),
          icon: _knownIcon(changes[kind]?.icon) ?? deadlineTypeIconKey(kind),
          daysBefore:
              days(changes[kind]?.daysBefore) ??
              days(legacyReminders.where((row) => row.type == kind).lastOrNull?.daysBefore) ??
              ReminderConfig.deadlineDaysBefore.lock,
          hidden: kind != DeadlineType.other && changes[kind]?.hiddenAt != null,
        ),
      ),
  ];
  final own = [
    for (final (index, row) in sorted.where((row) => row.kind == null).indexed)
      (
        position: row.position ?? builtInDeadlineKinds.length + index,
        category: DeadlineCategoryInfo(
          id: row.id,
          row: row,
          name: row.name?.blankToNull ?? deadlineTypeName(DeadlineType.other),
          icon: _knownIcon(row.icon) ?? deadlineTypeIconKey(DeadlineType.other),
          daysBefore: days(row.daysBefore) ?? ReminderConfig.deadlineDaysBefore.lock,
        ),
      ),
  ];
  final all = [...builtIn, ...own];
  // Equal positions (two phones moving categories at once) keep the default order.
  final ordered = all.stableSortedBy((entry) => entry.position);
  return [
    ...ordered.where((entry) => !entry.category.hidden).map((entry) => entry.category),
    ...ordered.where((entry) => entry.category.hidden).map((entry) => entry.category),
  ].lock;
}

String? _knownIcon(String? key) => key != null && deadlineCategoryIcons.containsKey(key) ? key : null;

/// "30,7,1" → [30, 7, 1], largest first, without duplicates or junk.
IList<int> parseReminderDays(String value) => ({
  for (final part in value.split(","))
    if (int.tryParse(part.trim()) case final days? when days >= 0) days,
}.toList()..sort((a, b) => b.compareTo(a))).lock;

/// [days] as stored: largest first, without duplicates.
String storeReminderDays(Iterable<int> days) => ({...days}.toList()..sort((a, b) => b.compareTo(a))).join(",");
