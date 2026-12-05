import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/module_tone.dart";
import "../utils/split_tags.dart";

/// A recipe in the list: clay icon tile, title, time · servings · tags, a heart for favourites.
class RecipeTile extends StatelessWidget {
  const RecipeTile({required this.recipe, required this.onTap, super.key});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.recipes;
    final c = context.appColors;
    final (background, _, iconColor) = ModuleTone.kitchen.colors(c);
    final minutes = recipe.totalMinutes;
    final meta = [
      if (minutes != null) t.minutes(n: minutes),
      t.servings(n: recipe.servings),
      ...splitTags(recipe.tags),
    ].join(" · ");
    return AppCard(
      onTap: onTap,
      semanticLabel: recipe.title,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SizedBox.square(
            dimension: AppSizes.tap,
            child: DecoratedBox(
              decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Icon(AppIcons.cookingPot, size: AppSizes.icon, color: iconColor),
            ),
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recipe.title, style: context.typo.bodyStrong),
                Text(meta, style: context.typo.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (recipe.favorite) ...[
            const Gap(AppSpacing.sm),
            Icon(AppIcons.heartFill, size: AppSizes.iconSmall, color: c.clay, semanticLabel: t.favorites),
          ],
        ],
      ),
    );
  }
}
