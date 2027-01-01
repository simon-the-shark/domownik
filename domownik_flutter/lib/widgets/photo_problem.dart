import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_card.dart";

/// Stands in for a photo that can't be shown, and says why. [onTap] tries again.
class PhotoProblem extends StatelessWidget {
  const PhotoProblem({required this.message, this.onTap, super.key});

  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(AppIcons.image, size: AppSizes.icon, color: context.appColors.inkMuted),
        const Gap(AppSpacing.md),
        Expanded(child: Text(message, style: context.typo.secondary)),
      ],
    ),
  );
}
