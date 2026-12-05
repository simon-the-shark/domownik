import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/calendar/calendar.dart";
import "../app_routes.dart";

class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CalendarScreen();
}
