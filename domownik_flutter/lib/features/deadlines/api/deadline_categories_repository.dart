import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../models/deadline_category_info.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/deadline_categories.dart";
import "../../../utils/store_changes.dart";

part "deadline_categories_repository.g.dart";

/// Writes the household's deadline categories. Reading goes through the shared `deadlineCategoriesProvider`.
/// Removing a category leaves its deadlines alone: they show under "Inne" (and come back if a built-in category is
/// restored). Kept alive: sheets close before their writes finish.
@Riverpod(keepAlive: true)
class DeadlineCategoriesRepository extends _$DeadlineCategoriesRepository {
  @override
  void build() {}

  /// Adds a category of the household's own at [position].
  Future<void> add({required String name, required String icon, required int position}) => writeInHousehold(
    ref,
    (session, transaction) => DeadlineCategory.db.insertRow(
      session,
      DeadlineCategory(name: name.trim(), icon: icon, position: position, createdAt: clock.now().toUtc()),
      transaction: transaction,
    ),
  );

  /// Renames [category] and changes its icon.
  Future<void> edit(DeadlineCategoryInfo category, {required String name, required String icon}) =>
      _change(category, (row) => row.copyWith(name: name.trim(), icon: icon));

  /// Sets the days before its deadlines to remind (empty: none).
  Future<void> setReminderDays(DeadlineCategoryInfo category, Iterable<int> days) =>
      _change(category, (row) => row.copyWith(daysBefore: storeReminderDays(days)));

  /// Hides a built-in category, deletes one of the household's own.
  Future<void> remove(DeadlineCategoryInfo category) async {
    if (!category.removable) return;
    final row = category.row;
    if (category.kind == null) {
      if (row == null) return;
      await writeInHousehold(
        ref,
        (session, transaction) => DeadlineCategory.db.deleteRow(session, row, transaction: transaction),
      );
      return;
    }
    await _change(category, (row) => row.copyWith(hiddenAt: clock.now().toUtc()));
  }

  /// Takes back [remove]: shows a hidden built-in category, stores one of the household's own again. That one keeps its
  /// id, so its deadlines find it.
  Future<void> restore(DeadlineCategoryInfo category) async {
    final row = category.row;
    if (category.kind == null) {
      if (row == null) return;
      await writeInHousehold(
        ref,
        (session, transaction) => DeadlineCategory.db.insertRow(session, row, transaction: transaction),
      );
      return;
    }
    await _change(category, (row) => row.copyWith()..hiddenAt = null);
  }

  /// Stores the order of [ordered] (the visible categories).
  Future<void> reorder(List<DeadlineCategoryInfo> ordered) async {
    for (final (position, category) in ordered.indexed) {
      if (category.row?.position != position) await _change(category, (row) => row.copyWith(position: position));
    }
  }

  /// Applies [change] to the stored row of [category], storing one for a built-in category first. Of several rows for
  /// one built-in category (made on two phones at once) the newest counts, as in `resolveDeadlineCategories`; the
  /// others are merged away.
  Future<void> _change(DeadlineCategoryInfo category, DeadlineCategory Function(DeadlineCategory row) change) =>
      writeInHousehold(ref, (session, transaction) async {
        final kind = category.kind;
        if (kind == null) {
          final id = category.id;
          final current = id == null ? null : await DeadlineCategory.db.findById(session, id, transaction: transaction);
          if (current != null) await change(current).storeChanges(session, since: current, transaction: transaction);
          return;
        }
        final existing = await DeadlineCategory.db.find(
          session,
          where: (t) => t.kind.equals(kind),
          orderBy: (t) => t.createdAt,
          transaction: transaction,
        );
        if (existing.isEmpty) {
          await DeadlineCategory.db.insertRow(
            session,
            change(DeadlineCategory(kind: kind, createdAt: clock.now().toUtc())),
            transaction: transaction,
          );
          return;
        }
        await change(existing.last).storeChanges(session, since: existing.last, transaction: transaction);
        if (existing.length > 1) {
          await DeadlineCategory.db.delete(session, existing.sublist(0, existing.length - 1), transaction: transaction);
        }
      });
}
