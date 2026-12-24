import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_quantity.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";

/// An ingredient scaled to the chosen servings. Tapping marks it as missing at home, also one that seems to be on the
/// shopping list already: the match by name is a guess, and what is there may not be enough.
class IngredientRow extends StatelessWidget {
  const IngredientRow({
    required this.ingredient,
    required this.scale,
    required this.onList,
    required this.missing,
    required this.onToggleMissing,
    super.key,
  });

  final Ingredient ingredient;
  final double scale;
  final bool onList;
  final bool missing;
  final VoidCallback onToggleMissing;

  @override
  Widget build(BuildContext context) {
    final t = context.t.recipes;
    final quantity = ingredient.quantity;
    final amount = formatQuantity(quantity == null ? null : quantity * scale, ingredient.unit);
    return Semantics(
      selected: missing,
      child: Pressable(
        onTap: onToggleMissing,
        shape: AppShapes.rounded(AppRadius.sm),
        semanticLabel: ingredient.name,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tap),
          child: Row(
            children: [
              SizedBox(
                width: AppSizes.tap * 2,
                child: Text(amount, style: context.typo.secondary),
              ),
              const Gap(AppSpacing.sm),
              Expanded(child: Text(ingredient.name, style: context.typo.body)),
              if (missing)
                StatusBadge(label: t.missing, tone: StatusTone.warning)
              else if (onList)
                StatusBadge(label: t.onList, tone: StatusTone.success),
            ],
          ),
        ),
      ),
    );
  }
}
