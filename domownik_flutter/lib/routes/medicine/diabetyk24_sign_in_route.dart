import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/medicine/medicine.dart";
import "../app_routes.dart";
import "medicine_route.dart";

/// Full screen above the tabs: the shop's page needs the room.
class Diabetyk24SignInRoute extends GoRouteData with $Diabetyk24SignInRoute {
  const Diabetyk24SignInRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      Diabetyk24SignInScreen(onDone: () => context.canPop() ? context.pop() : const MedicineRoute().go(context));
}
