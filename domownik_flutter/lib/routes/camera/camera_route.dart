import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/camera/camera.dart";
import "../app_routes.dart";
import "../deadlines/deadlines_route.dart";
import "../expenses/expense_new_route.dart";
import "../medicine/medicine_route.dart";
import "../recipes/recipe_new_route.dart";

/// The camera button: one photo, then the form for what it shows.
class CameraRoute extends GoRouteData with $CameraRoute {
  const CameraRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) => CameraScreen(
    onCancel: () => context.pop(),
    onKind: (kind) => switch (kind) {
      PhotoKind.receipt => const ExpenseNewRoute(scan: true).replace(context),
      PhotoKind.medicine => const MedicineRoute(scan: true).replace(context),
      PhotoKind.document => const DeadlinesRoute(scan: true).replace(context),
      PhotoKind.recipe => const RecipeNewRoute(scan: true).replace(context),
    },
  );
}
