import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../widgets/amount_text.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";

/// A row with an amount: an expense in the month list or a recurring charge. The amount goes below the text when the
/// row is too narrow for both (large text on a small phone).
class MoneyRow extends StatelessWidget {
  const MoneyRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.amount,
    this.onTap,
    this.muted = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String detail;

  /// Already formatted ("86,47 zł").
  final String amount;

  /// Null leaves the row inert (a sum the partner is not allowed to open).
  final VoidCallback? onTap;

  /// Dimmed (a paused charge).
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final titleStyle = context.typo.bodyStrong.copyWith(color: muted ? c.inkMuted : null);
    final money = AmountText(amount, style: titleStyle);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < MediaQuery.textScalerOf(context).scale(AppSizes.moneyRowMin);
          return Row(
            children: [
              Icon(icon, size: AppSizes.icon, color: c.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: titleStyle, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(detail, style: context.typo.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (stacked) money,
                  ],
                ),
              ),
              if (!stacked) ...[const Gap(AppSpacing.sm), money],
            ],
          );
        },
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return row;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      semanticLabel: "$title, $amount, $detail",
      child: row,
    );
  }
}

/// "Spożywcze · płaci Szymon · wspólne 60/40 · 20,00 zł dla kogoś innego".
String expenseDetail(Expense expense, HouseholdState? household) {
  final labels = t.expenses.row;
  final payer = household?.memberById(expense.payerId)?.name;
  final (:a, :b) = household.settlerNames;
  final ratio = expense.ours == 0 ? "" : formatRatio(expense.shareA * HouseholdConfig.ratioScale ~/ expense.ours);
  final onlyOthers = expense.ours == 0 && expense.others > 0;
  return [
    expenseCategoryName(expense.category),
    if (expense.payerId == null) labels.joint else if (payer != null) labels.paidBy(name: payer),
    switch (expense.split) {
      _ when onlyOthers => labels.onlyOthers,
      SplitKind.household => labels.shared(ratio: ratio),
      SplitKind.onlyA => labels.only(name: a),
      SplitKind.onlyB => labels.only(name: b),
      SplitKind.custom => labels.custom(ratio: ratio),
      SplitKind.items => labels.items,
    },
    if (expense.others > 0 && !onlyOthers)
      labels.partOthers(amount: formatMoney(expense.others, currency: expense.amountCurrency)),
    if (expense.originalAmount case final original?) "${formatMoneyInput(original)} ${expense.currency}",
  ].join(" · ");
}
