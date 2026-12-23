import "package:domownik/app/app.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/routes/router.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "pump_app.dart";

/// Pumps the whole app (router, guards, theme) on [container] and returns the router.
Future<GoRouter> pumpRouterApp(
  WidgetTester tester,
  ProviderContainer container, {
  String? location,
  Size? window,
}) async {
  window == null ? usePhoneSize(tester) : useWindowSize(tester, window);
  final router = createRouter(container);
  addTearDown(router.dispose);
  if (location != null) router.go(location);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(child: App(router: router)),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
