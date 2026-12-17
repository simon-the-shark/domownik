import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../utils/dates.dart";
import "../utils/home_widget_snapshot.dart";
import "../utils/month_key.dart";
import "active_deadlines_provider.dart";
import "household_provider.dart";
import "medicines_provider.dart";
import "month_expenses_provider.dart";
import "settings_provider.dart";
import "sync_session_provider.dart";

part "home_widget_provider.g.dart";

/// Everything on the shopping list still to buy, in the order it was added. For the home-screen widget.
@riverpod
Stream<IList<ShoppingItem>> openShoppingItems(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* ShoppingItem.db
      .watch(session, where: (t) => t.checkedAt.equals(null), orderBy: (t) => t.createdAt)
      .map((rows) => rows.toIList());
}

/// Tasks not done yet, on every list. For the home-screen widget.
@riverpod
Stream<IList<Task>> openTasks(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Task.db
      .watch(session, where: (t) => t.doneAt.equals(null), orderBy: (t) => t.dueOn)
      .map((rows) => rows.toIList());
}

/// What the home-screen widgets are drawn from; null until every source has loaded once.
@riverpod
HomeWidgetInputs? homeWidgetInputs(Ref ref) {
  final shopping = ref.watch(openShoppingItemsProvider).value;
  final tasks = ref.watch(openTasksProvider).value;
  final medicines = ref.watch(medicinesProvider).value;
  final deadlines = ref.watch(activeDeadlinesProvider).value;
  final expenses = ref.watch(monthExpensesProvider(monthKey(today()))).value;
  final household = ref.watch(householdStateProvider).value;
  final undatedTasks = ref.watch(settingsProvider.select((settings) => settings.widgetUndatedTasks));
  if (shopping == null || tasks == null || medicines == null || deadlines == null || expenses == null) return null;
  final me = household?.me?.id;
  return (
    shopping: shopping.unlock,
    tasks: [
      for (final task in tasks)
        if (task.ownerId == null || task.ownerId == me) task,
    ],
    medicines: medicines.unlock,
    deadlines: deadlines.unlock,
    monthExpenses: expenses.unlock,
    household: household,
    undatedTasks: undatedTasks,
  );
}
