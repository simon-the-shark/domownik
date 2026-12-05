import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/today/today.dart";
import "../app_routes.dart";
import "../deadlines/deadlines_route.dart";
import "../medicine/medicine_route.dart";
import "../recipes/recipes_route.dart";

class TodayRoute extends GoRouteData with $TodayRoute {
  const TodayRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => TodayScreen(
    onOpenRecipes: () => const RecipesRoute().go(context),
    onOpenDeadlines: () => const DeadlinesRoute().go(context),
    onOpenMedicine: () => const MedicineRoute().go(context),
  );
}
