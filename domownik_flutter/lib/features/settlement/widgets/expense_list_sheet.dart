import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";

/// The expenses behind one number of the settlement.
class ExpenseListSheet extends StatelessWidget {
  const ExpenseListSheet({required this.expenses, super.key});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      children: [
        for (final expense in expenses)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(
                  expenseCategoryIcon(expense.category),
                  size: AppSizes.iconSmall,
                  color: context.appColors.inkMuted,
                ),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(expense.title, style: context.typo.bodyStrong),
                      Text(formatDay(readDay(expense.spentOn)), style: context.typo.secondary),
                    ],
                  ),
                ),
                Text(formatMoney(expense.amount), style: context.typo.body),
              ],
            ),
          ),
      ],
    ),
  );
}
