// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";
import "package:flutter_animate/flutter_animate.dart";

import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

/// Square checkbox with `radius-xs` corners: `line-strong` outline, `cobalt` fill and a drawn tick when checked.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({required this.value, required this.onChanged, required this.semanticLabel, super.key});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  static const _boxSize = AppSizes.avatar - AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final shape = AppShapes.rounded(
      AppRadius.xs,
      side: value ? BorderSide.none : BorderSide(color: c.lineStrong, width: AppSizes.checkboxBorder),
    );
    final onChanged = this.onChanged;
    return Semantics(
      checked: value,
      child: Pressable(
        onTap: onChanged == null ? null : () => onChanged(!value),
        shape: AppShapes.rounded(AppRadius.xs),
        semanticLabel: semanticLabel,
        button: false,
        child: SizedBox.square(
          dimension: AppSizes.tap,
          child: Center(
            child: AnimatedContainer(
              duration: context.reduceMotion ? Duration.zero : MotionConfig.checkTick,
              width: _boxSize,
              height: _boxSize,
              decoration: ShapeDecoration(shape: shape, color: value ? c.cobalt : null),
              child: value
                  ? Icon(
                      AppIcons.check,
                      size: AppSizes.iconSmall,
                      color: c.onCobalt,
                    ).animate(autoPlay: !context.reduceMotion).scaleXY(begin: 0.4, duration: MotionConfig.checkTick)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
