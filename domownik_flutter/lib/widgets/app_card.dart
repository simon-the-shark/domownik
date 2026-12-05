// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code, unnecessary-nullable
import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

/// `surface` card with `radius-lg` corners. Pass [color] for a module tint, [onTap] to make it tappable.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadius.lg,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shape = AppShapes.rounded(radius);
    final card = DecoratedBox(
      decoration: ShapeDecoration(shape: shape, color: color ?? context.appColors.surface),
      child: Padding(padding: padding, child: child),
    );
    final onTap = this.onTap;
    if (onTap == null) return card;
    return Pressable(onTap: onTap, shape: shape, semanticLabel: semanticLabel, child: card);
  }
}
