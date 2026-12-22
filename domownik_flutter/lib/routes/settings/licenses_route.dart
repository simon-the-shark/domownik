import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/settings/settings.dart";
import "../app_routes.dart";
import "package_license_route.dart";
import "settings_route.dart";

class LicensesRoute extends GoRouteData with $LicensesRoute {
  const LicensesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => LicensesScreen(
    onBack: () => context.canPop() ? context.pop() : const SettingsRoute().go(context),
    onOpenPackage: (name) => PackageLicenseRoute(name: name).push<void>(context),
  );
}
