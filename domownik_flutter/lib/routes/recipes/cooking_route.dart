import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../../utils/parse_id.dart";
import "../app_routes.dart";
import "recipe_route.dart";

/// Full screen above the tabs.
class CookingRoute extends GoRouteData with $CookingRoute {
  const CookingRoute({required this.id, this.servings});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;
  final int? servings; // query param ?servings=

  @override
  Widget build(BuildContext context, GoRouterState state) => CookingScreen(
    id: parseId(id),
    servings: servings,
    onClose: () => context.canPop() ? context.pop() : RecipeRoute(id: id).go(context),
  );
}
