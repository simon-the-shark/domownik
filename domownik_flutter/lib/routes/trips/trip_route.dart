import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/trips/trips.dart";
import "../app_routes.dart";
import "packing_rules_route.dart";
import "trips_route.dart";

class TripRoute extends GoRouteData with $TripRoute {
  const TripRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => TripScreen(
    id: id,
    onBack: () => context.canPop() ? context.pop() : const TripsRoute().go(context),
    onOpenRules: () => const PackingRulesRoute().push<void>(context),
  );
}
