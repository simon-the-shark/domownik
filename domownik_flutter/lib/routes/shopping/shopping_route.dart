import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/shopping/shopping.dart";
import "../app_routes.dart";

class ShoppingRoute extends GoRouteData with $ShoppingRoute {
  const ShoppingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ShoppingScreen();
}
