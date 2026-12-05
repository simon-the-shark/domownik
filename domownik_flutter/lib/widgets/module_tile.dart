// `badge` is for the Dziś screen (deadline and medicine urgency, HANDOFF steps 5+). Remove once it is passed.
// ignore_for_file: unnecessary-nullable
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_card.dart";
import "module_tone.dart";

/// Small tile with the most important thing from one module (docs/design/components/ModuleTile.md).
/// Urgency is a [badge]; the tile never turns red.
class ModuleTile extends StatelessWidget {
  const ModuleTile({
    required this.tone,
    required this.icon,
    required this.title,
    required this.onTap,
    this.status,
    this.badge,
    super.key,
  });

  final ModuleTone tone;
  final IconData icon;
  final String title;
  final String? status;
  final Widget? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, iconColor) = tone.colors(context.appColors);
    final status = this.status;
    final badge = this.badge;
    return AppCard(
      color: background,
      radius: AppRadius.md,
      onTap: onTap,
      semanticLabel: [title, ?status].join(", "),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.icon, color: iconColor),
          const Gap(AppSpacing.sm),
          Text(title, style: context.typo.bodyStrong.copyWith(color: foreground), maxLines: 2),
          const Gap(AppSpacing.xs),
          if (status != null) Text(status, style: context.typo.secondary.copyWith(color: foreground), maxLines: 2),
          ?badge,
        ],
      ),
    );
  }
}
