import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/today/today.dart";
import "../app_routes.dart";

class TodayRoute extends GoRouteData with $TodayRoute {
  const TodayRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const TodayScreen();
}
