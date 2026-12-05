import "package:flutter/widgets.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";

/// − 4 porcje +
class ServingsStepper extends StatelessWidget {
  const ServingsStepper({required this.servings, required this.onChanged, super.key});

  final int servings;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.recipes;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          icon: AppIcons.minus,
          tooltip: t.lessServings,
          onPressed: () => onChanged(servings > 1 ? servings - 1 : 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(t.servings(n: servings), style: context.typo.bodyStrong),
        ),
        AppIconButton(icon: AppIcons.plus, tooltip: t.moreServings, onPressed: () => onChanged(servings + 1)),
      ],
    );
  }
}
