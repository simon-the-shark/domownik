import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

part "app_routes.g.dart";

// The URL tree. Top-level routes are declared here; child routes live in their own thin files under routes/ and are
// listed in the `routes:` of their parent's annotation. go_router_builder collects the top-level ones into $appRoutes.

/// `/`. Replaced by the tab shell (StatefulShellRoute) once the first feature lands.
@TypedGoRoute<IndexRoute>(path: "/")
class IndexRoute extends GoRouteData with $IndexRoute {
  const IndexRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SizedBox.shrink();
}
