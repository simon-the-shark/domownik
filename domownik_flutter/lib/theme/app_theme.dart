import "package:material_ui/material_ui.dart";

/// Base [ThemeData]. Colours, typography and extensions come from docs/design/tokens.json (HANDOFF step 2).
abstract class AppTheme {
  static ThemeData light() => _base(Brightness.light);

  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) =>
      ThemeData(brightness: brightness, splashFactory: NoSplash.splashFactory, highlightColor: Colors.transparent);
}
