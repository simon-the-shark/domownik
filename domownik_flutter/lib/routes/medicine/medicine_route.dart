import "dart:async";

import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/medicine/medicine.dart";
import "../app_routes.dart";
import "../today/today_route.dart";
import "diabetyk24_sign_in_route.dart";

class MedicineRoute extends GoRouteData with $MedicineRoute {
  const MedicineRoute({this.scan = false});

  /// Start from the camera button's photo: ?scan=true.
  final bool scan;

  @override
  Widget build(BuildContext context, GoRouterState state) => MedicineScreen(
    scanOnOpen: scan,
    onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
    onConnectDiabetyk24: () => unawaited(const Diabetyk24SignInRoute().push<void>(context)),
  );
}
