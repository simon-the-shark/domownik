import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";

/// Opens the widget built by `builder` in a bottom sheet with a handle and `radius-xl` top corners. Sheets replace dialogs.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder, required String title}) {
  final colors = context.appColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: colors.scrim.withValues(alpha: AppOpacity.scrim),
    builder: (context) => AppSheet(title: title, child: builder(context)),
  );
}

/// The sheet surface used by [showAppSheet]; also usable inline (Widgetbook, tests). The keyboard needs no padding
/// here: the app's builder already lifts every route above it.
class AppSheet extends StatelessWidget {
  const AppSheet({required this.child, required this.title, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: ShapeDecoration(shape: AppShapes.top(AppRadius.xl), color: c.surface, shadows: context.sheetShadow),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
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
            const Gap(AppSpacing.lg),
            Text(title, style: context.typo.title),
            const Gap(AppSpacing.lg),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
