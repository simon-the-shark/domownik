import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/settings/settings.dart";
import "../app_routes.dart";
import "licenses_route.dart";

class PackageLicenseRoute extends GoRouteData with $PackageLicenseRoute {
  const PackageLicenseRoute({required this.name});

  final String name;

  @override
  Widget build(BuildContext context, GoRouterState state) => PackageLicenseScreen(
    name: name,
    onBack: () => context.canPop() ? context.pop() : const LicensesRoute().go(context),
  );
}
