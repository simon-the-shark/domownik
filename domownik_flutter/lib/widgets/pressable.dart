// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:motor/motor.dart";

import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../core/haptics.dart";
import "../theme/theme_context.dart";

/// The press feedback of every tappable element: scale 0.97, an `ink` overlay with `pressed-overlay` opacity and a
/// light haptic. No ripple. Owns the haptic, so callers pass business-only callbacks.
class Pressable extends HookWidget {
  const Pressable({
    required this.child,
    required this.onTap,
    required this.shape,
    this.onLongPress,
    this.semanticLabel,
    this.button = true,
    super.key,
  });

  final Widget child;

  /// Null disables the element.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final ShapeBorder shape;
  final String? semanticLabel;
  final bool button;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    final enabled = onTap != null || onLongPress != null;
    final colors = context.appColors;
    final tap = onTap;
    final longPress = onLongPress;
    final content = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: shape,
        color: pressed.value ? colors.ink.withValues(alpha: AppOpacity.pressedOverlay) : null,
      ),
      child: child,
    );
    return Semantics(
      button: button,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => pressed.value = true : null,
        onTapUp: enabled ? (_) => pressed.value = false : null,
        onTapCancel: enabled ? () => pressed.value = false : null,
        onTap: tap == null ? null : AppHaptics.wrapperLight(tap),
        onLongPress: longPress == null ? null : AppHaptics.wrapperMedium(longPress),
        child: context.reduceMotion
            ? content
            : SingleMotionBuilder(
                value: pressed.value ? MotionConfig.pressedScale : 1,
                motion: MotionConfig.snappy,
                builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                child: content,
              ),
      ),
    );
  }
}
