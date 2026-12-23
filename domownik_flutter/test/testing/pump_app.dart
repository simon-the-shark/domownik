import "package:domownik/i18n/strings.g.dart";
import "package:domownik/theme/app_theme.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:hooks_riverpod/misc.dart" show Override;
import "package:material_ui/material_ui.dart";

/// Pumps [child] inside the app theme, translations and a [ProviderScope], on a phone unless a [window] is given.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  List<Override> overrides = const [],
  Size? window,
}) async {
  window == null ? usePhoneSize(tester) : useWindowSize(tester, window);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: TranslationProvider(
        child: MaterialApp(
          theme: brightness == Brightness.light ? AppTheme.light() : AppTheme.dark(),
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// 390 × 844 logical pixels, like the mockups.
void usePhoneSize(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A window of [size] logical pixels, e.g. a desktop browser. Call it after pumping to resize the window.
void useWindowSize(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
