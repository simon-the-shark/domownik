import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/expenses/expenses.dart";
import "../app_routes.dart";
import "expenses_route.dart";

/// Full screen above the tabs (the camera button and "dodaj paragon" open it).
class ExpenseNewRoute extends GoRouteData with $ExpenseNewRoute {
  const ExpenseNewRoute({this.store, this.scan = false, this.inbox, this.bank});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  final String? store; // query param ?store=

  /// Start with the receipt photo (the camera button): ?scan=true.
  final bool scan;

  /// Fill from a message of the household e-mail: `?inbox=<id>`.
  final String? inbox;

  /// Fill from a payment read from the household's bank: `?bank=<id>`.
  final String? bank;

  @override
  Widget build(BuildContext context, GoRouterState state) => ExpenseEditScreen(
    id: null,
    store: store,
    scanOnOpen: scan,
    inboxId: inbox,
    bankTransactionId: bank,
    onDone: () => context.canPop() ? context.pop() : const ExpensesRoute().go(context),
  );
}
