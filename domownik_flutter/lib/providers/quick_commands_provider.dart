import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../core/home_widgets.dart";
import "../core/logger.dart";
import "../utils/add_shopping_items.dart";
import "../utils/complete_task.dart";
import "../utils/current_household.dart";
import "../utils/parse_id.dart";
import "../utils/parse_quantity_line.dart";
import "../utils/quick_command.dart";
import "../utils/store_changes.dart";
import "auth_provider.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "quick_commands_provider.g.dart";

/// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
/// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
/// them to the other phone.
@Riverpod(keepAlive: true)
class QuickCommands extends _$QuickCommands {
  Future<int> _draining = Future.syncValue(0);

  @override
  void build() {}

  /// Applies the waiting commands; how many shopping items were added or ticked off. Without a household they go on
  /// waiting: in the personal space nobody would ever see them.
  ///
  /// One at a time: the app start, the household being read and a resume ask for it within moments, and two reading the
  /// queue at once would add its items twice.
  Future<int> drain() => _draining = _draining.then((_) => _drain(), onError: (_) => _drain());

  Future<int> _drain() async {
    if (!await _hasHousehold()) return 0;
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

  Future<bool> _hasHousehold() async {
    if (ref.read(authProvider) == null) return false;
    try {
      return await currentHousehold(await ref.read(syncSessionProvider.future)) != null;
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Widget and assistant commands wait: the database is not open", error, stackTrace);
      return false;
    }
  }

  /// Applies [commands] all or none: the queue goes back when this fails, and must not add the same items twice.
  Future<int> apply(List<QuickCommand> commands) async {
    final items = [
      for (final command in commands)
        if (command case AddToShoppingList(:final lines))
          for (final line in lines) ?parseQuantityLine(line),
    ];
    final checked = {
      for (final command in commands)
        if (command case CheckShoppingItem(:final id)) parseId(id),
    };
    final done = {
      for (final command in commands)
        if (command case CompleteTask(:final id)) parseId(id),
    };
    if (items.isEmpty && checked.isEmpty && done.isEmpty) return 0;
    return writeInHousehold(ref, (session, transaction) async {
      final me = await myMemberId(ref, session, transaction: transaction);
      if (items.isNotEmpty) {
        await addShoppingItems(session, transaction, items, source: ShoppingSource.manual, addedBy: me);
      }
      return items.length +
          await _check(session, transaction, checked, me: me) +
          await _complete(session, transaction, done, me: me);
    });
  }

  Future<int> _check(
    DatabaseSession session,
    Transaction transaction,
    Set<UuidValue> ids, {
    required UuidValue? me,
  }) async {
    if (ids.isEmpty) return 0;
    final rows = await ShoppingItem.db.find(
      session,
      where: (t) => t.id.inSet(ids) & t.checkedAt.equals(null),
      transaction: transaction,
    );
    final now = clock.now().toUtc();
    for (final row in rows) {
      await row.copyWith(checkedAt: now, checkedBy: me).storeChanges(session, since: row, transaction: transaction);
    }
    return rows.length;
  }

  /// Ticks off tasks from the "Zadania" widget (it lists only mine and the shared ones); a repeating task gets its
  /// next occurrence, as in the app.
  Future<int> _complete(
    DatabaseSession session,
    Transaction transaction,
    Set<UuidValue> ids, {
    required UuidValue? me,
  }) async {
    if (ids.isEmpty) return 0;
    final rows = await Task.db.find(
      session,
      where: (t) => t.id.inSet(ids) & t.doneAt.equals(null),
      transaction: transaction,
    );
    final now = clock.now().toUtc();
    for (final row in rows) {
      await completeTask(session, transaction, row, doneBy: me, now: now);
    }
    return rows.length;
  }
}
