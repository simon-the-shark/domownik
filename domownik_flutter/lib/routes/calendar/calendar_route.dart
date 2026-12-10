import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/calendar/calendar.dart";
import "../app_routes.dart";
import "../camera/camera_route.dart";
import "../deadlines/deadlines_route.dart";
import "../medicine/medicine_route.dart";
import "../trips/trips_route.dart";

class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => CalendarScreen(
    onOpenDeadlines: () => const DeadlinesRoute().go(context),
    onOpenMedicine: () => const MedicineRoute().go(context),
    onCamera: () => const CameraRoute().push<void>(context),
    onPlanTrip: (eventId) => TripsRoute(eventId: eventId).go(context),
  );
}
