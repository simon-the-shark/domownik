import "package:material_ui/material_ui.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../config/spacing_config.dart";
import "../gen/fonts.gen.dart";
import "app_colors.dart";
import "app_page_transitions.dart";
import "typography.dart";

/// [ThemeData] is only the base: our widgets read colours and text styles from [AppColors] and [AppTypography]
/// (`context.appColors`, `context.typo`).
abstract class AppTheme {
  static ThemeData light() => _base(Brightness.light, AppColors.light);

  static ThemeData dark() => _base(Brightness.dark, AppColors.dark);

  /// Skeletons in our colours: the package's own follow the phone's brightness, not the theme picked in Settings.
  static SkeletonizerConfigData skeletons(AppColors colors, {required bool animated}) => SkeletonizerConfigData(
    effectResolver: (_) => animated
        ? ShimmerEffect(baseColor: colors.line, highlightColor: colors.surfaceSunk)
        : SolidColorEffect(color: colors.line),
  );

  static ThemeData _base(Brightness brightness, AppColors colors) {
    final typography = AppTypography.from(colors);
    return ThemeData(
      brightness: brightness,
      fontFamily: FontFamily.onest,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      scaffoldBackgroundColor: colors.bg,
      canvasColor: colors.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: colors.cobalt, brightness: brightness).copyWith(
        primary: colors.cobalt,
        onPrimary: colors.onCobalt,
        surface: colors.surface,
        onSurface: colors.ink,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.cobalt,
        selectionColor: colors.cobaltSoft,
        selectionHandleColor: colors.cobalt,
      ),
      // Names of icon buttons under the mouse.
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: colors.inverse, borderRadius: BorderRadius.circular(AppRadius.sm)),
        textStyle: typography.caption.copyWith(color: colors.onInverse),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      ),
      // Native page transitions per platform (swipe-back on iOS kept), each page on an opaque background.
      pageTransitionsTheme: AppPageTransitions.theme(),
      extensions: [colors, typography],
    );
  }
}
