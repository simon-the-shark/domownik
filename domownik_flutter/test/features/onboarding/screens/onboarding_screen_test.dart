import "package:domownik/config/household_config.dart";
import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("step 1 validates the household form before calling the server", (tester) async {
    await pumpApp(tester, OnboardingScreen(onDone: () {}), overrides: widgetTestOverrides(withHousehold: false));

    spotText(t.onboarding.household.title).existsOnce();
    spotText(t.onboarding.step(current: 1, count: HouseholdConfig.onboardingSteps)).existsOnce();

    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.create)));
    await tester.pump();
    spotText(t.common.validation.required).existsAtLeastOnce();
  });

  testWidgets("switches to joining with a code", (tester) async {
    await pumpApp(tester, OnboardingScreen(onDone: () {}), overrides: widgetTestOverrides(withHousehold: false));

    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    spotText(t.onboarding.join.title).existsOnce();
    spotText(t.onboarding.join.codeLabel).existsOnce();
  });

  testWidgets("goes back a step, but not from the first one", (tester) async {
    await pumpApp(tester, OnboardingScreen(onDone: () {}), overrides: widgetTestOverrides(withHousehold: false));

    spot<AppIconButton>().doesNotExist();
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    spotText(t.onboarding.join.title).existsOnce();

    await act.tap(spot<AppIconButton>());
    await tester.pump();
    spotText(t.onboarding.household.title).existsOnce();
    spot<AppIconButton>().doesNotExist();
  });

  testWidgets("offers to sign out until the household exists", (tester) async {
    await pumpApp(tester, OnboardingScreen(onDone: () {}), overrides: widgetTestOverrides(withHousehold: false));

    spot<AppButton>().withChild(spotText(t.onboarding.signOut)).existsOnce();
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    spot<AppButton>().withChild(spotText(t.onboarding.signOut)).existsOnce();
  });
}
