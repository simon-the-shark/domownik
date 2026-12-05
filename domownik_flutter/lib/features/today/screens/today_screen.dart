import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/module_tile.dart";
import "../../../widgets/module_tone.dart";

/// The day at a glance. For now: the way into the modules that have no tab of their own.
class TodayScreen extends StatelessWidget {
  const TodayScreen({required this.onOpenRecipes, super.key});

  final VoidCallback onOpenRecipes;

  @override
  Widget build(BuildContext context) {
    final t = context.t.today;
    return AppScreen(
      title: t.title,
      slivers: [
        SliverToBoxAdapter(
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ModuleTile(
                    tone: ModuleTone.kitchen,
                    icon: AppIcons.cookingPot,
                    title: t.modules.recipes,
                    status: t.modules.recipesStatus,
                    onTap: onOpenRecipes,
                  ),
                ),
                const Gap(AppSpacing.sm),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
