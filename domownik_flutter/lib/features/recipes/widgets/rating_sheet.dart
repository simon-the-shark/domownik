import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/recipes_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/pressable.dart";

/// 1–5 stars, then "save that we cooked it". Pops with the rating (null = no stars given).
class RatingSheet extends HookWidget {
  const RatingSheet({required this.onSave, super.key});

  final ValueChanged<int?> onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.recipes.cooking;
    final c = context.appColors;
    final rating = useState<int?>(null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var star = 1; star <= RecipesConfig.maxRating; star++)
              Semantics(
                selected: rating.value == star,
                child: Pressable(
                  onTap: () => rating.value = star,
                  shape: const CircleBorder(),
                  semanticLabel: t.rateStar(n: star),
                  child: SizedBox.square(
                    dimension: AppSizes.tap,
                    child: Icon(
                      (rating.value ?? 0) >= star ? AppIcons.starFill : AppIcons.star,
                      size: AppSizes.icon,
                      color: (rating.value ?? 0) >= star ? c.mustard : c.inkMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Gap(AppSpacing.lg),
        AppButton(label: t.saveCooked, expand: true, onPressed: () => onSave(rating.value)),
      ],
    );
  }
}
