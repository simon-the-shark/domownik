import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../../utils/parse_id.dart";
import "../app_routes.dart";
import "cooking_route.dart";
import "recipe_edit_route.dart";
import "recipes_route.dart";

class RecipeRoute extends GoRouteData with $RecipeRoute {
  const RecipeRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => RecipeScreen(
    id: parseId(id),
    onBack: () => context.canPop() ? context.pop() : const RecipesRoute().go(context),
    onEdit: () => RecipeEditRoute(id: id).push<void>(context),
    onCook: (servings) => CookingRoute(id: id, servings: servings).push<void>(context),
  );
}
