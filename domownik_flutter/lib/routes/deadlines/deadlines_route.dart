import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/deadlines/deadlines.dart";
import "../app_routes.dart";
import "../today/today_route.dart";

class DeadlinesRoute extends GoRouteData with $DeadlinesRoute {
  const DeadlinesRoute({this.scan = false, this.inbox});

  /// Start from the camera button's photo: ?scan=true.
  final bool scan;

  /// Start with a new deadline filled from a message of the household e-mail: `?inbox=<id>`.
  final String? inbox;

  @override
  Widget build(BuildContext context, GoRouterState state) => DeadlinesScreen(
    scanOnOpen: scan,
    inboxId: inbox,
    onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
  );
}
