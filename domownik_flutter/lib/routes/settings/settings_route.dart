import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/apartment/apartment.dart";
import "../../features/bank/bank.dart";
import "../../features/calendar/calendar.dart";
import "../../features/inbox/inbox.dart";
import "../../features/settings/settings.dart";
import "../../features/shopping/shopping.dart";
import "../app_routes.dart";
import "../expenses/split_rules_route.dart";
import "../more/more_route.dart";
import "licenses_route.dart";
import "logs_route.dart";

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => SettingsScreen(
    onBack: () => context.canPop() ? context.pop() : const MoreRoute().go(context),
    onOpenRatios: () => const SplitRulesRoute().go(context),
    onOpenBoard: () => const BoardRoute().go(context),
    onOpenLicenses: () => const LicensesRoute().go(context),
    onOpenLogs: () => const LogsRoute().go(context),
    connections: const [GoogleCalendarCard(), MailboxSettingsCard(), CookidooCard(), TomojdomCard(), BankCard()],
  );
}
