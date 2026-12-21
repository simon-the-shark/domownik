import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../models/receipt_line.dart";

/// Receipt lines split on their own (cosmetics only for one person, a friend's shopping for nobody); the rest of the
/// receipt is shared.
class ReceiptLines extends StatelessWidget {
  const ReceiptLines({
    required this.lines,
    required this.amount,
    required this.ratioA,
    required this.nameA,
    required this.nameB,
    required this.onAdd,
    required this.onEdit,
    required this.onSplit,
    super.key,
  });

  final List<ReceiptLine> lines;

  /// The whole receipt, grosze.
  final int amount;

  /// Person A's share of the shared part.
  final int ratioA;
  final String nameA;
  final String? nameB;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final void Function(int index, SplitKind split) onSplit;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.lines;
    final c = context.appColors;
    final listed = lines.fold(0, (total, line) => total + line.amount);
    final rest = amount - listed;
    final nameB = this.nameB;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.hint, style: context.typo.secondary),
        const Gap(AppSpacing.sm),
        for (final (index, line) in lines.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pressable(
                  onTap: () => onEdit(index),
                  shape: AppShapes.rounded(AppRadius.sm),
                  semanticLabel: "${line.name}, ${formatMoney(line.amount)}",
                  child: Row(
                    children: [
                      Expanded(child: Text(line.name, style: context.typo.bodyStrong)),
                      if (line.discount > 0) ...[
                        Text(t.discount(amount: formatMoney(line.discount)), style: context.typo.secondary),
                        const Gap(AppSpacing.sm),
                      ],
                      Text(formatMoney(line.amount), style: context.typo.bodyStrong),
                    ],
                  ),
                ),
                const Gap(AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final (kind, label) in [
                      (SplitKind.household, t.shared),
                      (SplitKind.onlyA, nameA),
                      if (nameB != null) (SplitKind.onlyB, nameB),
                      (othersLine, t.others),
                    ])
                      AppChip(label: label, selected: line.split == kind, onTap: () => onSplit(index, kind)),
                  ],
                ),
              ],
            ),
          ),
        Text(
          rest < 0
              ? t.tooMuch(amount: formatMoney(-rest))
              : t.rest(amount: formatMoney(rest), ratio: formatRatio(ratioA)),
          style: context.typo.secondary.copyWith(color: rest < 0 ? c.danger : null),
        ),
        const Gap(AppSpacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: t.add,
            icon: AppIcons.plus,
            variant: AppButtonVariant.soft,
            size: AppButtonSize.small,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}
