import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../app_routes.dart";
import "../today/today_route.dart";
import "recipe_new_route.dart";
import "recipe_route.dart";

class RecipesRoute extends GoRouteData with $RecipesRoute {
  const RecipesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => RecipesScreen(
    onOpen: (id) => RecipeRoute(id: id.uuid).push<void>(context),
    onAdd: () => const RecipeNewRoute().push<void>(context),
    onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
  );
}
