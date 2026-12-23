import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/expenses_writer.dart";
import "../api/recurring_charges_provider.dart";
import "../widgets/charge_sheet.dart";
import "../widgets/money_row.dart";
import "expenses_screen_fixtures.dart";

/// Rent, utilities and subscriptions: defined once, offered as an expense every month.
class RecurringChargesScreen extends ConsumerWidget {
  const RecurringChargesScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses.charges;
    final writer = ref.watch(expensesWriterProvider.notifier);

    Future<void> open(RecurringCharge? charge) async {
      final household = await ref.read(householdStateProvider.future);
      if (!context.mounted) return;
      await showAppSheet<void>(
        context,
        title: charge == null ? t.sheet.newTitle : t.sheet.editTitle,
        builder: (_) => ChargeSheet(
          charge: charge,
          household: household,
          onDeleted: (deleted) {
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: context.t.common.deleted(name: deleted.title),
              onUndo: () => unawaited(writer.restoreCharge(deleted)),
            );
          },
        ),
      );
    }

    Widget list(List<RecurringCharge> charges, {required bool interactive}) => AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Column(
        children: [
          for (final charge in charges)
            _ChargeRow(
              charge: charge,
              detail: _detail(charge),
              onTap: interactive ? () => unawaited(open(charge)) : () {},
            ),
        ],
      ),
    );

    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      onBack: onBack,
      trailing: [AppIconButton(icon: AppIcons.plus, tooltip: t.add, onPressed: () => unawaited(open(null)))],
      slivers: [
        SliverToBoxAdapter(
          child: switch (ref.watch(recurringChargesProvider)) {
            AsyncError(:final error, :final stackTrace) => ErrorView(error, stackTrace: stackTrace),
            AsyncData(:final value) when value.isEmpty => EmptyState(
              message: t.empty,
              icon: AppIcons.repeat,
              actionLabel: t.add,
              onAction: () => unawaited(open(null)),
            ),
            AsyncData(:final value) => list(value.toList(), interactive: true),
            _ => Skeletonizer(child: list(recurringChargesFixture, interactive: false)),
          },
        ),
      ],
    );
  }

  static String _detail(RecurringCharge charge) => [
    t.expenses.charges.every(day: charge.dayOfMonth),
    expenseCategoryName(charge.category),
    if (charge.variable) t.expenses.charges.variable,
    if (!charge.active) t.expenses.charges.paused,
  ].join(" · ");
}

class _ChargeRow extends StatelessWidget {
  const _ChargeRow({required this.charge, required this.detail, required this.onTap});

  final RecurringCharge charge;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MoneyRow(
    icon: expenseCategoryIcon(charge.category),
    title: charge.title,
    detail: detail,
    amount: formatMoney(charge.amount),
    muted: !charge.active,
    onTap: onTap,
  );
}
