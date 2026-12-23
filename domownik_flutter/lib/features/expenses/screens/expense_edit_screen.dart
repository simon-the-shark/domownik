import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/personal_expense.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/expense_by_id_provider.dart";
import "../api/expense_items_provider.dart";
import "../widgets/expense_edit_form.dart";

/// New expense (no [id]; [store] pre-filled from the shopping list) or editing an existing one. The form opens once
/// what it starts from is loaded: also the household, which says who pays by default and the ratio.
class ExpenseEditScreen extends ConsumerWidget {
  const ExpenseEditScreen({
    required this.id,
    required this.store,
    required this.scanOnOpen,
    required this.onDone,
    this.inboxId,
    super.key,
  });

  final UuidValue? id;
  final String? store;

  /// A new expense filled from a message of the household e-mail ("Do przejrzenia").
  final String? inboxId;

  /// A new expense opened from the camera button starts by photographing the receipt.
  final bool scanOnOpen;

  /// Called after saving, deleting or cancelling.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses;
    final (id, inboxId) = (this.id, this.inboxId);
    Widget frame([Widget? sliver]) => AppScreen(
      title: id == null ? t.edit.newTitle : t.edit.editTitle,
      leading: AppIconButton(icon: AppIcons.x, tooltip: context.t.common.cancel, onPressed: onDone),
      slivers: [?sliver],
    );
    Widget failed(Object error, StackTrace stackTrace) => frame(SliverErrorView(error, stackTrace: stackTrace));

    final householdAsync = ref.watch(householdStateProvider);
    final household = householdAsync.value;
    if (household == null) {
      return switch (householdAsync) {
        AsyncError(:final error, :final stackTrace) => failed(error, stackTrace),
        _ => frame(),
      };
    }
    if (id != null) {
      final items = ref.watch(expenseItemsProvider(id));
      return switch (ref.watch(expenseByIdProvider(id))) {
        AsyncError(:final error, :final stackTrace) => failed(error, stackTrace),
        AsyncData(value: null) => frame(
          SliverToBoxAdapter(
            child: EmptyState(message: t.edit.notFound, icon: AppIcons.receipt),
          ),
        ),
        AsyncData(value: final expense?) when isPartnerPersonal(expense, household) => frame(
          SliverToBoxAdapter(child: Text(t.personal.hidden, style: context.typo.body)),
        ),
        AsyncData(value: final expense?) when items.hasValue => ExpenseEditForm(
          key: ValueKey(id),
          household: household,
          expense: expense,
          items: items.requireValue,
          onDone: onDone,
        ),
        _ => switch (items) {
          AsyncError(:final error, :final stackTrace) => failed(error, stackTrace),
          _ => frame(),
        },
      };
    }
    if (inboxId != null) {
      return switch (ref.watch(inboxDocumentProvider(inboxId))) {
        AsyncError(:final error, :final stackTrace) => failed(error, stackTrace),
        AsyncData(:final value) => ExpenseEditForm(
          key: ValueKey(inboxId),
          household: household,
          inbox: value,
          onDone: onDone,
        ),
        _ => frame(),
      };
    }
    return ExpenseEditForm(household: household, store: store, scanOnOpen: scanOnOpen, onDone: onDone);
  }
}
