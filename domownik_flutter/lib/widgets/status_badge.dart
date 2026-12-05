// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";

enum StatusTone { warning, danger, success, info, neutral, cobalt, kitchen }

/// Pill with a state: icon plus one or two words, never colour alone (docs/design/components/StatusBadge.md).
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.tone, this.icon, super.key});

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final (background, foreground) = switch (tone) {
      StatusTone.warning => (c.warningSoft, c.onWarningSoft),
      StatusTone.danger => (c.dangerSoft, c.onDangerSoft),
      StatusTone.success => (c.sageSoft, c.onSageSoft),
      StatusTone.info => (c.mustardSoft, c.onMustardSoft),
      StatusTone.neutral => (c.surfaceSunk, c.inkMuted),
      StatusTone.cobalt => (c.cobaltSoft, c.onCobaltSoft),
      StatusTone.kitchen => (c.claySoft, c.onClaySoft),
    };
    final icon = this.icon;
    return DecoratedBox(
      decoration: ShapeDecoration(shape: AppShapes.pill, color: background),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: AppSizes.iconBadge, color: foreground), const Gap(AppSpacing.xs)],
            Flexible(
              child: Text(
                label,
                style: context.typo.badge.copyWith(color: foreground),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
