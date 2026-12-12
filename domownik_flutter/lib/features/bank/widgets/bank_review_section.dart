import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/currency_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/bank_transactions_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/undo_snackbar.dart";

/// Payments from the household's bank in "Do przejrzenia" (a sliver). Each becomes an expense only through the
/// expense form; nothing shows while there is nothing to review.
class BankReviewSection extends ConsumerWidget {
  const BankReviewSection({required this.onExpense, super.key});

  /// Opens the expense form filled from the payment with this id.
  final ValueChanged<String> onExpense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.bank.review;
    final payments = ref.watch(pendingBankTransactionsProvider).value;
    if (payments == null || payments.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final actions = ref.watch(bankTransactionActionsProvider.notifier);

    void dismiss(List<BankTransaction> dismissed) {
      unawaited(actions.setStatus(dismissed, InboxStatus.dismissed));
      showUndoSnackbar(
        context,
        message: dismissed.length == 1 ? t.dismissed : t.dismissedAll(n: dismissed.length),
        onUndo: () => unawaited(actions.setStatus(dismissed, InboxStatus.pending)),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(t.title(n: payments.length), style: context.typo.section),
              ),
              if (payments.length > 1)
                AppButton(
                  label: t.dismissAll,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: () => dismiss(payments.toList()),
                ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: Text(t.hint, style: context.typo.secondary)),
        const SliverGap(AppSpacing.sm),
        SliverList.list(
          children: [
            for (final payment in payments)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _PaymentCard(
                  payment: payment,
                  onExpense: () => onExpense(payment.id!.uuid),
                  onDismiss: () => dismiss([payment]),
                ),
              ),
          ],
        ),
        const SliverGap(AppSpacing.md),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment, required this.onExpense, required this.onDismiss});

  final BankTransaction payment;
  final VoidCallback onExpense;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.t.bank.review;
    final c = context.appColors;
    final amount = payment.currency == CurrencyConfig.home
        ? formatMoney(payment.amount)
        : "${formatMoneyInput(payment.amount)} ${payment.currency}";
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.bank, size: AppSizes.icon, color: c.inkMuted),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  payment.counterparty ?? t.unknownCounterparty,
                  style: context.typo.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(amount, style: context.typo.bodyStrong),
            ],
          ),
          if (payment.description case final description?) ...[
            const Gap(AppSpacing.xs),
            Text(description, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
          Text(
            "${payment.accountLabel} · ${formatDay(readDay(payment.bookedOn))}",
            style: context.typo.caption.copyWith(color: c.inkMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (payment.category case final category?) ...[
            const Gap(AppSpacing.xs),
            Row(
              children: [
                Icon(expenseCategoryIcon(category), size: AppSizes.iconSmall, color: c.inkMuted),
                const Gap(AppSpacing.xs),
                Text(expenseCategoryName(category), style: context.typo.secondary),
              ],
            ),
          ],
          const Gap(AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(label: t.saveExpense, icon: AppIcons.receipt, size: AppButtonSize.small, onPressed: onExpense),
              AppButton(
                label: t.dismiss,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: onDismiss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
