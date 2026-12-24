import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:motor/motor.dart";

import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../core/haptics.dart";
import "../hooks/use_keyboard_focus.dart";
import "../theme/theme_context.dart";

/// The press feedback of every tappable element: scale 0.97, an `ink` overlay with `pressed-overlay` opacity and a
/// light haptic. No ripple. Owns the haptic, so callers pass business-only callbacks.
///
/// With a mouse it also gets the hand cursor and a `hover-overlay`, with a keyboard a `cobalt` focus border and
/// Enter/Space.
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

  /// Read before the texts inside [child], not instead of them (a card may hold buttons of its own): leave it out when
  /// they say it all, or wrap a text it repeats in `ExcludeSemantics`.
  final String? semanticLabel;
  final bool button;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    final hovered = useState(false);
    final focused = useState(false);
    final focusNode = useKeyboardFocusNode();
    final enabled = onTap != null || onLongPress != null;
    final colors = context.appColors;
    final tap = onTap;
    final longPress = onLongPress;
    final shape = this.shape;
    final overlay = pressed.value
        ? AppOpacity.pressedOverlay
        : enabled && hovered.value
        ? AppOpacity.hoverOverlay
        : null;
    final content = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: enabled && focused.value && shape is OutlinedBorder
            ? shape.copyWith(
                side: BorderSide(color: colors.cobalt, width: AppSizes.focusBorder),
              )
            : shape,
        color: overlay == null ? null : colors.ink.withValues(alpha: overlay),
      ),
      child: child,
    );
    final activate = tap == null ? null : AppHaptics.wrapperLight(tap);
    return Semantics(
      button: button,
      enabled: enabled,
      label: semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: focusNode,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (value) => hovered.value = value,
        onShowFocusHighlight: (value) => focused.value = value,
        actions: {
          // Space and Enter; on web Enter sends an intent of its own.
          if (activate != null) ...{
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => activate()),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => activate()),
          },
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => pressed.value = true : null,
          onTapUp: enabled ? (_) => pressed.value = false : null,
          onTapCancel: enabled ? () => pressed.value = false : null,
          onTap: activate,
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
      ),
    );
  }
}
