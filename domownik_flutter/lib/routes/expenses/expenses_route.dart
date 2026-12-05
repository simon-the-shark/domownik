import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../app_routes.dart";

class ExpensesRoute extends GoRouteData with $ExpensesRoute {
  const ExpensesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ExpensesScreen();
}
