// Used by the base widgets in widgets/ (HANDOFF step 3). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:material_ui/material_ui.dart";

import "app_colors.dart";
import "shadows.dart";
import "typography.dart";

extension ThemeContextX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;

  AppTypography get typo => Theme.of(this).extension<AppTypography>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  List<BoxShadow> get floatShadow => isDark ? AppShadows.floatDark : AppShadows.floatLight;

  List<BoxShadow> get sheetShadow => isDark ? AppShadows.sheetDark : AppShadows.sheetLight;

  /// Whether motion should be skipped (reduce motion in system settings).
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
