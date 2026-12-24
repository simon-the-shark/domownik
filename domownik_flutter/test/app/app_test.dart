import "dart:async";

import "package:domownik/features/auth/auth.dart";
import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik/theme/app_colors.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart" show AuthSuccess;
import "package:skeletonizer/skeletonizer.dart";
import "package:spot/spot.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/pump_router.dart";

void main() {
  testWidgets("signed out users land on sign-in", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides(signedIn: false)));

    spot<SignInScreen>().existsOnce();
  });

  testWidgets("signed in without a household goes to onboarding", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides(withHousehold: false)));

    spot<OnboardingScreen>().existsOnce();
  });

  testWidgets("with a household opens Today and switches tabs", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()));

    spot<TabShell>().existsOnce();
    spotText(t.today.title).existsAtLeastOnce();

    await act.tap(spotText(t.common.tabs.more));
    await tester.pumpAndSettle();
    spotText(t.more.modules.settings).existsOnce();
  });

  testWidgets("leaving the household closes the open sheet and goes to onboarding", (tester) async {
    final states = StreamController<HouseholdState>();
    addTearDown(states.close);
    final container = createContainer(overrides: widgetTestOverrides(household: (ref) => states.stream));
    states.add(fixtureHouseholdState());
    await pumpRouterApp(tester, container);
    await act.tap(spotText(t.common.tabs.more));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.more.modules.settings));
    await tester.pumpAndSettle();
    final leave = find.text(t.settings.household.leave.button);
    await tester.scrollUntilVisible(leave, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(leave);
    await tester.pumpAndSettle();
    await act.tap(spotText(t.settings.household.leave.button));
    await tester.pumpAndSettle();
    spotText(t.settings.household.leave.confirm).existsOnce();

    states.add(fixtureHouseholdState(withHousehold: false));
    await tester.pumpAndSettle();

    spot<OnboardingScreen>().existsOnce();
    spotText(t.settings.household.leave.confirm).doesNotExist();
  });

  testWidgets("signing in after an account without a household doesn't show that account's onboarding", (tester) async {
    final other = UuidValue.fromString("01900000-0000-7000-8000-0000000000ff");
    final mine = fixtureHouseholdState();
    final auth = _SwitchableAuth(other);
    final loaded = Completer<HouseholdState>();
    final container = createContainer(
      overrides: widgetTestOverrides(
        auth: () => auth,
        household: (ref) async* {
          final userId = ref.watch(authProvider)?.authUserId;
          if (userId == null) throw const SignedOutException();
          yield userId == other ? HouseholdState(userId: other) : await loaded.future;
        },
      ),
    );
    await pumpRouterApp(tester, container);
    spot<OnboardingScreen>().existsOnce();

    auth.become(null);
    await tester.pumpAndSettle();
    spot<SignInScreen>().existsOnce();

    // The household is still on its way: no onboarding, not even for a moment.
    auth.become(mine.userId);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    spot<OnboardingScreen>().doesNotExist();
    spot<TabShell>().existsOnce();

    loaded.complete(mine);
    await tester.pumpAndSettle();
    spot<TabShell>().existsOnce();
    spot<OnboardingScreen>().doesNotExist();
  });

  testWidgets("skeletons shimmer in theme colours and stand still with reduced motion", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()));
    PaintingEffect effect() =>
        SkeletonizerConfig.of(tester.element(find.byType(TabShell))).resolveEffect(Brightness.light);
    expect((effect() as ShimmerEffect).colors, contains(AppColors.light.line));

    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pump();
    expect(effect(), isA<SolidColorEffect>());
  });
}

class _SwitchableAuth extends FakeAuth {
  _SwitchableAuth(super.userId);

  void become(UuidValue? userId) => state = userId == null
      ? null
      : AuthSuccess(authStrategy: "jwt", token: "test", authUserId: userId, scopeNames: const {});
}
