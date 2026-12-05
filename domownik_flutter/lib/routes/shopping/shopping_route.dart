import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/shopping/shopping.dart";
import "../app_routes.dart";
import "../expenses/expenses_route.dart";

class ShoppingRoute extends GoRouteData with $ShoppingRoute {
  const ShoppingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ShoppingScreen(onAddReceipt: () => const ExpensesRoute().go(context));
}
