import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

/// Pill for filters and pickers: `surface-sunk`, or `cobalt` when [selected]. Selection is also announced, not only
/// shown by colour.
class AppChip extends StatelessWidget {
  const AppChip({required this.label, required this.selected, required this.onTap, this.icon, super.key});

  final String label;
  final bool selected;

  /// Null when the chip only shows something.
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final foreground = selected ? c.onCobalt : c.ink;
    final icon = this.icon;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        shape: AppShapes.pill,
        semanticLabel: label,
        button: onTap != null,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: AppShapes.pill, color: selected ? c.cobalt : c.surfaceSunk),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconSmall, color: foreground),
                  const Gap(AppSpacing.xs),
                ],
                Flexible(
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      style: context.typo.secondary.copyWith(color: foreground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
