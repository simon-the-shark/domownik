import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/settlement/settlement.dart";
import "../../utils/dates.dart";
import "../../utils/month_key.dart";
import "../app_routes.dart";
import "../reports/report_route.dart";
import "expenses_route.dart";

class SettlementRoute extends GoRouteData with $SettlementRoute {
  const SettlementRoute({this.month});

  /// "2026-11"; the current month when missing or malformed.
  final String? month; // query param ?month=

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final shown = parseMonthKey(month) ?? monthKey(today());
    return SettlementScreen(
      month: shown,
      onBack: () => context.canPop() ? context.pop() : const ExpensesRoute().go(context),
      onMonth: (value) => SettlementRoute(month: value).replace(context),
      onOpenReport: () => ReportRoute(month: shown).push<void>(context),
    );
  }
}
