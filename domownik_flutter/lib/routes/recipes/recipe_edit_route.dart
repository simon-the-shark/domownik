import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/recipes/recipes.dart";
import "../../utils/parse_id.dart";
import "../app_routes.dart";

class RecipeEditRoute extends GoRouteData with $RecipeEditRoute {
  const RecipeEditRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => RecipeEditScreen(
    id: parseId(id),
    onSaved: (_) => context.pop(),
    onCancel: () => context.pop(),
    // The form and the recipe under it, back to wherever the recipe was opened from.
    onDeleted: () => GoRouter.of(context)
      ..pop()
      ..pop(),
  );
}
