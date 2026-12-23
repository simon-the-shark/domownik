import "package:flutter/services.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "../utils/window_size.dart";
import "app_icon_button.dart";
import "app_shapes.dart";

/// Opens the widget built by `builder` in a bottom sheet with a handle and `radius-xl` top corners. Sheets replace
/// dialogs. In a window wider than a phone the same sheet opens in the middle, with a close button.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder, required String title}) {
  final barrierColor = context.appColors.scrim.withValues(alpha: AppOpacity.scrim);
  if (context.windowSize != WindowSize.compact) {
    return showDialog<T>(
      context: context,
      barrierColor: barrierColor,
      builder: (context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.dialog),
            // In a browser a focused text field keeps Escape to itself.
            child: Shortcuts(
              shortcuts: const {SingleActivator(LogicalKeyboardKey.escape): DismissIntent()},
              child: AppSheet(
                title: title,
                onClose: () => Navigator.of(context).pop(),
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: barrierColor,
    builder: (context) => AppSheet(title: title, child: builder(context)),
  );
}

/// The sheet surface used by [showAppSheet]; also usable inline (Widgetbook, tests). The keyboard needs no padding
/// here: the app's builder already lifts every route above it.
class AppSheet extends StatelessWidget {
  const AppSheet({required this.child, required this.title, this.onClose, super.key});

  final String title;
  final Widget child;

  /// Set when the sheet stands in the middle of the window: all corners are round and a close button replaces the
  /// handle, as there is nothing to drag.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final onClose = this.onClose;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: onClose == null ? AppShapes.top(AppRadius.xl) : AppShapes.rounded(AppRadius.xl),
        color: c.surface,
        shadows: context.sheetShadow,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          onClose == null ? AppSpacing.md : AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl + (onClose == null ? MediaQuery.paddingOf(context).bottom : 0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onClose == null) ...[
              Center(
                child: SizedBox(
                  width: AppSizes.sheetHandleWidth,
                  height: AppSizes.sheetHandleHeight,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(shape: AppShapes.pill, color: c.line),
                  ),
                ),
              ),
              const Gap(AppSpacing.lg),
              Text(title, style: context.typo.title),
            ] else
              Row(
                children: [
                  Expanded(child: Text(title, style: context.typo.title)),
                  const Gap(AppSpacing.sm),
                  AppIconButton(icon: AppIcons.x, tooltip: context.t.common.close, onPressed: onClose),
                ],
              ),
            const Gap(AppSpacing.lg),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
