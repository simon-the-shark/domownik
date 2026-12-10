import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/trips/trips.dart";
import "../app_routes.dart";
import "trips_route.dart";

class PackingRulesRoute extends GoRouteData with $PackingRulesRoute {
  const PackingRulesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PackingRulesScreen(onBack: () => context.canPop() ? context.pop() : const TripsRoute().go(context));
}
