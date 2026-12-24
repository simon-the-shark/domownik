import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/pump_router.dart";

void main() {
  // Not pumpAndSettle: screens still loading shimmer forever.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets("a household without me in it (joining was cut short) opens onboarding", (tester) async {
    final whole = fixtureHouseholdState();
    final withoutMe = HouseholdState(userId: whole.userId, household: whole.household, members: whole.others.toIList());
    await pumpRouterApp(
      tester,
      createContainer(overrides: widgetTestOverrides(household: (ref) => Stream.value(withoutMe))),
    );
    spot<OnboardingScreen>().existsOnce();
  });

  testWidgets("an unknown address leads back to Today", (tester) async {
    final router = await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()));
    router.go("/nie-ma");
    await settle(tester);
    spotText(t.common.notFound).existsOnce();
    await act.tap(spotText(t.common.goToToday));
    await settle(tester);
    spot<TodayScreen>().existsOnce();
  });
}
