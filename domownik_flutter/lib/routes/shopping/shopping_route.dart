import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/shopping/shopping.dart";
import "../app_routes.dart";
import "../camera/camera_route.dart";
import "../expenses/expense_new_route.dart";

class ShoppingRoute extends GoRouteData with $ShoppingRoute {
  const ShoppingRoute({this.add, this.focus = false});

  /// Items to put on the list, from Google Assistant ("Dodaj mleko do listy w Domowniku"): ?add=mleko
  final String? add;

  /// Opens the list ready to type a new item, from the widget's "Dodaj" button: ?focus=true
  final bool focus;

  @override
  Widget build(BuildContext context, GoRouterState state) => ShoppingScreen(
    onAddReceipt: (store) => ExpenseNewRoute(store: store).push<void>(context),
    onCamera: () => const CameraRoute().push<void>(context),
    addOnOpen: add,
    focusAddOnOpen: focus,
    onAddedOnOpen: () => const ShoppingRoute().replace(context),
  );
}
