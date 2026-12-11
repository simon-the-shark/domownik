import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/settings/settings.dart";
import "../app_routes.dart";
import "settings_route.dart";

class LogsRoute extends GoRouteData with $LogsRoute {
  const LogsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LogsScreen(onBack: () => context.canPop() ? context.pop() : const SettingsRoute().go(context));
}
