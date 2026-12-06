import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../app_routes.dart";
import "recipe_route.dart";

class RecipeNewRoute extends GoRouteData with $RecipeNewRoute {
  const RecipeNewRoute({this.url});

  /// A web page to read the recipe from: ?url=
  final String? url;

  @override
  Widget build(BuildContext context, GoRouterState state) => RecipeEditScreen(
    id: null,
    importUrl: url,
    onSaved: (id) => RecipeRoute(id: id.uuid).replace(context),
    onCancel: () => context.pop(),
    onDeleted: () => context.pop(),
  );
}
