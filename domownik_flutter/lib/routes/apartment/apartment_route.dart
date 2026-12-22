import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/apartment/apartment.dart";
import "../app_routes.dart";
import "../more/more_route.dart";
import "../settings/settings_route.dart";

class ApartmentRoute extends GoRouteData with $ApartmentRoute {
  const ApartmentRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => ApartmentScreen(
    onBack: () => context.canPop() ? context.pop() : const MoreRoute().go(context),
    onOpenSettings: () => const SettingsRoute().push<void>(context),
  );
}
