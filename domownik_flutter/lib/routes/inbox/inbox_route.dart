import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/bank/bank.dart";
import "../../features/inbox/inbox.dart";
import "../app_routes.dart";
import "../deadlines/deadlines_route.dart";
import "../expenses/expense_new_route.dart";
import "../more/more_route.dart";

/// "Do przejrzenia": messages of the household e-mail.
class InboxRoute extends GoRouteData with $InboxRoute {
  const InboxRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => InboxScreen(
    onBack: () => context.canPop() ? context.pop() : const MoreRoute().go(context),
    onExpense: (id) => ExpenseNewRoute(inbox: id).push<void>(context),
    onDeadline: (id) => DeadlinesRoute(inbox: id).push<void>(context),
    bankPayments: BankReviewSection(onExpense: (id) => ExpenseNewRoute(bank: id).push<void>(context)),
  );
}
