import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../app_routes.dart";
import "../camera/camera_route.dart";
import "expense_new_route.dart";
import "expense_route.dart";
import "recurring_charges_route.dart";
import "settlement_route.dart";
import "split_rules_route.dart";

class ExpensesRoute extends GoRouteData with $ExpensesRoute {
  const ExpensesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => ExpensesScreen(
    onAdd: () => const ExpenseNewRoute().push<void>(context),
    onOpen: (id) => ExpenseRoute(id: id.uuid).push<void>(context),
    onOpenCharges: () => const RecurringChargesRoute().push<void>(context),
    onOpenRatios: () => const SplitRulesRoute().push<void>(context),
    onOpenSettlement: (month) => SettlementRoute(month: month).push<void>(context),
    onCamera: () => const CameraRoute().push<void>(context),
  );
}
