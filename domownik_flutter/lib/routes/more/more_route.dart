import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/more/more.dart";
import "../app_routes.dart";

class MoreRoute extends GoRouteData with $MoreRoute {
  const MoreRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const MoreScreen();
}
