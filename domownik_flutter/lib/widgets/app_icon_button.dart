import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "pressable.dart";

/// Round icon-only button on `surface` (back, add, more). [tooltip] is also the semantic label.
/// A null [onPressed] disables it and dims the icon. [filled] draws it in `cobalt` for the one main action of a
/// screen header (the camera on the tab screens).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.filled = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Icon colour; `ink` by default, `on-cobalt` when [filled].
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Pressable(
      onTap: onPressed,
      shape: const CircleBorder(),
      semanticLabel: tooltip,
      child: SizedBox.square(
        dimension: AppSizes.tap,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: const CircleBorder(), color: filled ? c.cobalt : c.surface),
          child: Opacity(
            opacity: onPressed == null ? AppOpacity.disabled : 1,
            child: Icon(icon, size: AppSizes.icon, color: color ?? (filled ? c.onCobalt : c.ink)),
          ),
        ),
      ),
    );
  }
}
