import "package:go_router/go_router.dart";

import "app_routes.dart";
import "not_found.dart";

/// The app router. Created once in `app/bootstrap.dart`; auth gating goes into `redirect` here
/// (refreshed through `refreshListenable`) together with the sign-in route.
GoRouter createRouter() => GoRouter(routes: $appRoutes, errorBuilder: buildNotFound);
