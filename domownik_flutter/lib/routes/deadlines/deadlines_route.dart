import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/deadlines/deadlines.dart";
import "../app_routes.dart";
import "../today/today_route.dart";

class DeadlinesRoute extends GoRouteData with $DeadlinesRoute {
  const DeadlinesRoute({this.scan = false});

  /// Start from the camera button's photo: ?scan=true.
  final bool scan;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeadlinesScreen(
    scanOnOpen: scan,
    onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
  );
}
