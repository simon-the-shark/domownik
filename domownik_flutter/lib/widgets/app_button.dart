import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

enum AppButtonVariant { primary, soft, outlined, text }

enum AppButtonSize { regular, small }

/// Pill button (docs/design/components/Button.md). One primary button per screen.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.expand = false,
    super.key,
  });

  static const _maxLines = 2;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (colors.cobalt, colors.onCobalt, null),
      AppButtonVariant.soft => (colors.cobaltSoft, colors.onCobaltSoft, null),
      AppButtonVariant.outlined => (null, colors.ink, BorderSide(color: colors.lineStrong)),
      AppButtonVariant.text => (null, colors.cobalt, null),
    };
    final small = size == AppButtonSize.small;
    final shape = border == null ? AppShapes.pill : StadiumBorder(side: border);
    final icon = this.icon;
    return Opacity(
      opacity: onPressed == null ? AppOpacity.disabled : 1,
      child: Pressable(
        onTap: onPressed,
        shape: shape,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: shape, color: background),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: small ? AppSizes.buttonSmall : AppSizes.button,
              minWidth: small ? AppSizes.buttonSmall : AppSizes.tap,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: small ? AppSpacing.md : AppSpacing.xl, vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: small ? AppSizes.iconSmall : AppSizes.icon, color: foreground),
                    const Gap(AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: context.typo.button.copyWith(color: foreground),
                      textAlign: TextAlign.center,
                      // A label that doesn't fit wraps; what the button does must never be cut.
                      maxLines: _maxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
