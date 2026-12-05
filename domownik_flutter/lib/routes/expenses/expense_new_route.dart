import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../app_routes.dart";
import "expenses_route.dart";

/// Full screen above the tabs (the camera button and "dodaj paragon" open it).
class ExpenseNewRoute extends GoRouteData with $ExpenseNewRoute {
  const ExpenseNewRoute({this.store});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String? store; // query param ?store=

  @override
  Widget build(BuildContext context, GoRouterState state) => ExpenseEditScreen(
    id: null,
    store: store,
    onDone: () => context.canPop() ? context.pop() : const ExpensesRoute().go(context),
  );
}
