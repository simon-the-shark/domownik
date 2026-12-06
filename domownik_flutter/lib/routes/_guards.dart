import "package:flutter/foundation.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../models/household_state.dart";
import "../providers/auth_provider.dart";
import "../providers/household_provider.dart";
import "app_routes.dart";
import "today/today_route.dart";

/// Signed out → sign-in; signed in without a household → onboarding; otherwise away from sign-in.
/// While the household is still loading from the local database, nothing is redirected.
String? requireHousehold(ProviderContainer container, GoRouterState state) {
  final location = state.matchedLocation;
  final signIn = const SignInRoute().location;
  final onboarding = const OnboardingRoute().location;
  if (container.read(authProvider) == null) return location == signIn ? null : signIn;

  final household = container.read(householdStateProvider);
  if (!household.hasValue) return location == signIn ? const TodayRoute().location : null;
  if (household.requireValue.household == null) return location == onboarding ? null : onboarding;
  return location == signIn ? const TodayRoute().location : null;
}

/// Re-runs the redirect when auth or the household changes. Also keeps the household provider listened.
class GuardRefresh extends ChangeNotifier {
  GuardRefresh(ProviderContainer container) {
    _subscriptions = [
      container.listen(authProvider, (_, _) => notifyListeners()),
      container.listen<AsyncValue<HouseholdState>>(householdStateProvider, (previous, next) {
        if (previous?.value?.household?.id != next.value?.household?.id || previous?.hasValue != next.hasValue) {
          notifyListeners();
        }
      }),
    ];
  }

  late final List<ProviderSubscription<Object?>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }
}
