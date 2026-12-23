import "package:flutter/widgets.dart";
import "package:material_ui/material_ui.dart" show Tooltip, TooltipTriggerMode;

import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "pressable.dart";

/// Round icon-only button on `surface` (back, add, more). [tooltip] shows under the mouse and is the semantic label.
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
    return Tooltip(
      message: tooltip,
      // Only for the mouse: on a phone a long press does nothing, as before.
      triggerMode: TooltipTriggerMode.manual,
      waitDuration: MotionConfig.tooltipDelay,
      excludeFromSemantics: true,
      child: Pressable(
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
      ),
    );
  }
}
