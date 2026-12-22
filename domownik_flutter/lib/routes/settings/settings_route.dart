import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/apartment/apartment.dart";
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
    onOpenRatios: () => const SplitRulesRoute().push<void>(context),
    onOpenBoard: () => const BoardRoute().push<void>(context),
    onOpenLicenses: () => const LicensesRoute().push<void>(context),
    onOpenLogs: () => const LogsRoute().push<void>(context),
    connections: const [GoogleCalendarCard(), MailboxSettingsCard(), CookidooCard(), TomojdomCard()],
  );
}
