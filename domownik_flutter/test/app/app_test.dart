import "package:domownik/features/auth/auth.dart";
import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:flutter_test/flutter_test.dart";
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
}
