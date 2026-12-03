import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/{{name.snakeCase()}}/{{name.snakeCase()}}.dart";
import "../app_routes.dart";

/// Add `TypedGoRoute<{{name.pascalCase()}}Route>(path: "{{name.paramCase()}}")` to its parent in `app_routes.dart`.
class {{name.pascalCase()}}Route extends GoRouteData with ${{name.pascalCase()}}Route {
  const {{name.pascalCase()}}Route();

  @override
  Widget build(BuildContext context, GoRouterState state) => const {{name.pascalCase()}}Screen();
}
