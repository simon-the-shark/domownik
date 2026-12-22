import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "_guards.dart";
import "app_routes.dart";
import "not_found.dart";

/// The app router, created once in `app/bootstrap.dart` with the app-wide container (route guards read auth and
/// household state from it). [initialLocation] is a link that opened the app before the router existed.
GoRouter createRouter(ProviderContainer container, {String? initialLocation}) {
  // Screens are pushed, so that back returns to where they were opened from; keep the address bar on them (web refresh).
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: $appRoutes,
    errorBuilder: buildNotFound,
    refreshListenable: GuardRefresh(container),
    redirect: (context, state) => requireHousehold(container, state),
  );
}
