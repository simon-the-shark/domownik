import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../core/home_widgets.dart";
import "../core/logger.dart";
import "../utils/next_due.dart";
import "../utils/parse_id.dart";
import "../utils/parse_quantity_line.dart";
import "../utils/quick_command.dart";
import "household_provider.dart";
import "shopping_list_writer.dart";

part "quick_commands_provider.g.dart";

/// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
/// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
/// them to the other phone.
@Riverpod(keepAlive: true)
class QuickCommands extends _$QuickCommands {
  @override
  void build() {}

  /// Applies the waiting commands; how many shopping items were added or ticked off.
  Future<int> drain() async {
    final queue = await HomeWidgets.takeQueue();
    if (queue == null || queue.trim().isEmpty) return 0;
    try {
      return await apply(parseQuickCommands(queue));
    } on Exception catch (error, stackTrace) {
      // Not signed in yet or the database is closed: keep them for the next start.
      appLogger.warning("Could not apply widget and assistant commands", error, stackTrace);
      await HomeWidgets.putBack(queue);
      return 0;
    }
  }

  Future<int> apply(List<QuickCommand> commands) async {
    final lines = [
      for (final command in commands)
        if (command case AddToShoppingList(:final lines)) ...lines,
    ];
    final checked = {
      for (final command in commands)
        if (command case CheckShoppingItem(:final id)) parseId(id),
    };
    final done = {
      for (final command in commands)
        if (command case CompleteTask(:final id)) parseId(id),
    };
    final items = [for (final line in lines) ?parseQuantityLine(line)];
    var applied = 0;
    if (items.isNotEmpty) {
      applied += (await ref.read(shoppingListWriterProvider.notifier).add(items, source: ShoppingSource.manual)).length;
    }
    if (checked.isNotEmpty) applied += await _check(checked);
    if (done.isNotEmpty) applied += await _complete(done);
    return applied;
  }

  Future<int> _check(Set<UuidValue> ids) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final rows = await ShoppingItem.db.find(
      session,
      where: (t) => t.id.inSet(ids) & t.checkedAt.equals(null),
      transaction: transaction,
    );
    final now = clock.now().toUtc();
    await ShoppingItem.db.update(session, [
      for (final row in rows) row.copyWith(checkedAt: now, checkedBy: me),
    ], transaction: transaction);
    return rows.length;
  });

  /// Ticks off tasks from the "Zadania" widget (it lists only mine and the shared ones); a repeating task gets its
  /// next occurrence, as in the app.
  Future<int> _complete(Set<UuidValue> ids) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final rows = await Task.db.find(
      session,
      where: (t) => t.id.inSet(ids) & t.doneAt.equals(null),
      transaction: transaction,
    );
    final now = clock.now().toUtc();
    await Task.db.update(session, [
      for (final row in rows) row.copyWith(doneAt: now, doneBy: me),
    ], transaction: transaction);
    await Task.db.insert(session, [
      for (final row in rows)
        if (nextDue(row.dueOn, row.repeat) case final next?)
          row.copyWith(id: null, dueOn: next, doneAt: null, doneBy: null, createdAt: now),
    ], transaction: transaction);
    return rows.length;
  });
}
