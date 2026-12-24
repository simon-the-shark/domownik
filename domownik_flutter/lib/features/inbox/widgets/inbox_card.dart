import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/currency_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/status_badge.dart";

/// One message from the household e-mail: what was read out of it and the ways to save it.
class InboxCard extends ConsumerWidget {
  const InboxCard({
    required this.document,
    required this.onOpen,
    required this.onExpense,
    required this.onDeadline,
    required this.onDismiss,
    super.key,
  });

  final InboxDocument document;

  /// Shows the message itself.
  final VoidCallback onOpen;
  final VoidCallback onExpense;
  final VoidCallback onDeadline;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox;
    final c = context.appColors;
    final id = document.id;
    final files = id == null ? null : ref.watch(recordAttachmentsProvider(id.uuid)).value;
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final amount = document.amount;
    final due = document.dueOn;
    final (icon, label, tone) = switch (document.kind) {
      InboxKind.invoice => (AppIcons.receipt, t.kinds.invoice, StatusTone.warning),
      InboxKind.receipt => (AppIcons.receipt, t.kinds.receipt, StatusTone.info),
      InboxKind.document => (AppIcons.fileText, t.kinds.document, StatusTone.cobalt),
      InboxKind.unknown => (AppIcons.envelope, t.kinds.unknown, StatusTone.neutral),
    };
    final prefersDeadline = document.kind == InboxKind.document;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizes.icon, color: c.inkMuted),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  document.title ?? document.subject,
                  style: context.typo.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(label: label, tone: tone),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(document.subject, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(
            t.from(sender: document.sender, day: formatDay(readDay(document.receivedAt.toLocal()))),
            style: context.typo.caption.copyWith(color: c.inkMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (amount != null || due != null || document.category != null || document.deadlineType != null) ...[
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                if (amount != null)
                  _Fact(
                    icon: AppIcons.coins,
                    text: document.currency == null || document.currency == CurrencyConfig.home
                        ? formatMoney(amount)
                        : "${formatMoneyInput(amount)} ${document.currency}",
                  ),
                if (due != null)
                  _Fact(
                    icon: AppIcons.calendarCheck,
                    text: t.due(day: formatDay(readDay(due))),
                  ),
                if (document.category case final category?)
                  _Fact(icon: expenseCategoryIcon(category), text: expenseCategoryName(category)),
                if (document.deadlineType case final type? when prefersDeadline)
                  _Fact(icon: deadlineKindLabel(type, categories).icon, text: deadlineKindLabel(type, categories).name),
              ],
            ),
          ],
          if (files != null && files.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            for (final file in files) _Fact(icon: AppIcons.paperclip, text: file.fileName),
          ],
          const Gap(AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: t.saveExpense,
                icon: AppIcons.receipt,
                size: AppButtonSize.small,
                variant: prefersDeadline ? AppButtonVariant.soft : AppButtonVariant.primary,
                onPressed: onExpense,
              ),
              AppButton(
                label: t.saveDeadline,
                icon: AppIcons.shieldCheck,
                size: AppButtonSize.small,
                variant: prefersDeadline ? AppButtonVariant.primary : AppButtonVariant.soft,
                onPressed: onDeadline,
              ),
              AppButton(
                label: t.message.show,
                icon: AppIcons.envelope,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: onOpen,
              ),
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

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AppSizes.iconSmall, color: context.appColors.inkMuted),
      const Gap(AppSpacing.xs),
      Flexible(
        child: Text(text, style: context.typo.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}
