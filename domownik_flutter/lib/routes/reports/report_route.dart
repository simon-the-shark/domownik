import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/reports/reports.dart";
import "../../utils/dates.dart";
import "../../utils/month_key.dart";
import "../app_routes.dart";
import "../expenses/settlement_route.dart";
import "../today/today_route.dart";

class ReportRoute extends GoRouteData with $ReportRoute {
  const ReportRoute({this.month});

  /// "2026-11"; last month when missing or malformed.
  final String? month; // query param ?month=

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final shown = parseMonthKey(month) ?? shiftMonth(monthKey(today()), -1);
    return ReportScreen(
      month: shown,
      onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
      onMonth: (value) => ReportRoute(month: value).replace(context),
      onOpenSettlement: () => SettlementRoute(month: shown).push<void>(context),
    );
  }
}
