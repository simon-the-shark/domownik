import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/shopping_list_keys_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/product_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/section_label.dart";
import "../models/recipe_detail.dart";
import "ingredient_row.dart";
import "servings_stepper.dart";

/// The recipe's ingredients for the chosen [servings]: tapped ones are [missing] and go to the shopping list together.
class IngredientsCard extends ConsumerWidget {
  const IngredientsCard({
    required this.detail,
    required this.servings,
    required this.onServings,
    required this.missing,
    required this.onMissing,
    required this.onAddMissing,
    super.key,
  });

  final RecipeDetail detail;
  final int servings;
  final ValueChanged<int> onServings;
  final ISet<UuidValue> missing;
  final ValueChanged<ISet<UuidValue>> onMissing;
  final VoidCallback onAddMissing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.recipes;
    final onList = ref.watch(shoppingListKeysProvider).value ?? const ISetConst<String>({});
    final sections = <String?, List<Ingredient>>{};
    for (final item in detail.ingredients) {
      (sections[item.section] ??= []).add(item);
    }
    final missingCount = detail.ingredients.where((item) => missing.contains(item.id)).length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.ingredients, style: context.typo.section)),
              ServingsStepper(servings: servings, onChanged: onServings),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(t.markMissingHint, style: context.typo.secondary),
          for (final MapEntry(key: section, value: items) in sections.entries) ...[
            if (section != null) ...[const Gap(AppSpacing.sm), SectionLabel(section)],
            for (final item in items)
              IngredientRow(
                ingredient: item,
                scale: servings / detail.recipe.servings,
                onList: onList.contains(productKey(item.name)),
                missing: missing.contains(item.id),
                onToggleMissing: () => onMissing(missing.toggle(item.id!)),
              ),
          ],
          if (missingCount > 0) ...[
            const Gap(AppSpacing.md),
            AppButton(
              label: t.addMissing(n: missingCount),
              icon: AppIcons.basket,
              variant: AppButtonVariant.soft,
              onPressed: onAddMissing,
            ),
          ],
        ],
      ),
    );
  }
}
