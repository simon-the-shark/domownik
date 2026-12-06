import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/medicine/medicine.dart";
import "../app_routes.dart";
import "../today/today_route.dart";

class MedicineRoute extends GoRouteData with $MedicineRoute {
  const MedicineRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      MedicineScreen(onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context));
}
