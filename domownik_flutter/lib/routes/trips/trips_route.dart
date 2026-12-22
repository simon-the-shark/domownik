import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/trips/trips.dart";
import "../app_routes.dart";
import "../more/more_route.dart";
import "trip_route.dart";

class TripsRoute extends GoRouteData with $TripsRoute {
  const TripsRoute({this.eventId});

  /// Plan the trip for this calendar event and open it: ?eventId=…
  final String? eventId;

  @override
  Widget build(BuildContext context, GoRouterState state) => TripsScreen(
    eventId: eventId,
    onBack: () => context.canPop() ? context.pop() : const MoreRoute().go(context),
    onOpenTrip: (id) => TripRoute(id: id).push<void>(context),
  );
}
