import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../widgets/amount_text.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/settlement_math.dart";

class SettlementCategories extends StatelessWidget {
  const SettlementCategories({required this.breakdown, required this.onShow, super.key});

  final MonthBreakdown breakdown;
  final void Function(String title, List<Expense> expenses) onShow;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement.categories;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          for (final category in breakdown.categories)
            _CategoryRow(
              label: expenseCategoryName(category.category),
              ratio: switch (category.ratioA) {
                final ratio? => formatRatio(ratio),
                null => t.mixed,
              },
              amount: category.amount,
              onTap: () => onShow(expenseCategoryName(category.category), category.expenses),
            ),
          if (breakdown.joint.amount > 0)
            _CategoryRow(
              label: t.joint,
              ratio: null,
              amount: breakdown.joint.amount,
              onTap: () => onShow(t.joint, breakdown.joint.expenses),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.label, required this.ratio, required this.amount, required this.onTap});

  final String label;
  final String? ratio;
  final int amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = this.ratio;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.xs),
      semanticLabel: "$label, ${formatMoney(amount)}",
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.tap),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final name = Text(label, style: context.typo.body);
            final ratioText = [
              if (ratio != null) ...[Text(ratio, style: context.typo.secondary), const Gap(AppSpacing.md)],
            ];
            final money = AmountText(formatMoney(amount), style: context.typo.bodyStrong);
            // With a big system font the numbers go below the name.
            return constraints.maxWidth < MediaQuery.textScalerOf(context).scale(AppSizes.moneyRowMin)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      name,
                      Row(
                        children: [
                          ...ratioText,
                          Flexible(child: money),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: name),
                      ...ratioText,
                      money,
                    ],
                  );
          },
        ),
      ),
    );
  }
}
