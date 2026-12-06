import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/deadlines/deadlines.dart";
import "../app_routes.dart";
import "../today/today_route.dart";

class DeadlinesRoute extends GoRouteData with $DeadlinesRoute {
  const DeadlinesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      DeadlinesScreen(onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context));
}
