import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../app_routes.dart";
import "expenses_route.dart";

class SplitRulesRoute extends GoRouteData with $SplitRulesRoute {
  const SplitRulesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      SplitRulesScreen(onBack: () => context.canPop() ? context.pop() : const ExpensesRoute().go(context));
}
