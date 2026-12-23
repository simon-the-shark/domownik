import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../../../config/spacing_config.dart";
import "../../../utils/expense_labels.dart";
import "../../../widgets/app_chip.dart";

/// Picks an expense category.
class CategoryChips extends StatelessWidget {
  const CategoryChips({required this.selected, required this.onSelected, super.key});

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final category in ExpenseCategory.values)
        AppChip(
          label: expenseCategoryName(category),
          icon: expenseCategoryIcon(category),
          selected: category == selected,
          onTap: () => onSelected(category),
        ),
    ],
  );
}
