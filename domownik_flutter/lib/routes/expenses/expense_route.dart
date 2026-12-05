import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../../utils/parse_id.dart";
import "../app_routes.dart";
import "expenses_route.dart";

class ExpenseRoute extends GoRouteData with $ExpenseRoute {
  const ExpenseRoute({required this.id});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => ExpenseEditScreen(
    id: parseId(id),
    store: null,
    scanOnOpen: false,
    onDone: () => context.canPop() ? context.pop() : const ExpensesRoute().go(context),
  );
}
