import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../app_routes.dart";
import "recipe_route.dart";

class RecipeNewRoute extends GoRouteData with $RecipeNewRoute {
  const RecipeNewRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => RecipeEditScreen(
    id: null,
    onSaved: (id) => RecipeRoute(id: id.uuid).replace(context),
    onCancel: () => context.pop(),
    onDeleted: () => context.pop(),
  );
}
