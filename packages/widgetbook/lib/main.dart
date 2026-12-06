import "package:domownik/i18n/strings.g.dart";
import "package:domownik/theme/app_theme.dart";
import "package:material_ui/material_ui.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

import "main.directories.g.dart";

void main() => runApp(TranslationProvider(child: const WidgetbookApp()));

@widgetbook.App()
class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) => Widgetbook.material(
    directories: directories,
    addons: [
      // MaterialThemeAddon expects Flutter's own ThemeData; ours comes from material_ui.
      ThemeAddon<ThemeData>(
        themes: [
          WidgetbookTheme(name: "Light", data: AppTheme.light()),
          WidgetbookTheme(name: "Dark", data: AppTheme.dark()),
        ],
        themeBuilder: (context, theme, child) => Theme(data: theme, child: child),
      ),
    ],
  );
}
