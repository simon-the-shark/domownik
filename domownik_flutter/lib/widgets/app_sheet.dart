// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:material_ui/material_ui.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";

/// Opens the widget built by `builder` in a bottom sheet with a handle and `radius-xl` top corners. Sheets replace dialogs.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final colors = context.appColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: colors.scrim.withValues(alpha: AppOpacity.scrim),
    builder: (context) => AppSheet(child: builder(context)),
  );
}

/// The sheet surface used by [showAppSheet]; also usable inline (Widgetbook, tests).
class AppSheet extends StatelessWidget {
  const AppSheet({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final title = this.title;
    return DecoratedBox(
      decoration: ShapeDecoration(shape: AppShapes.top(AppRadius.xl), color: c.surface, shadows: context.sheetShadow),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: SizedBox(
                width: AppSizes.sheetHandleWidth,
                height: AppSizes.sheetHandleHeight,
                child: DecoratedBox(
                  decoration: ShapeDecoration(shape: AppShapes.pill, color: c.line),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (title != null) ...[Text(title, style: context.typo.title), const SizedBox(height: AppSpacing.lg)],
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
