import "dart:async";

import "package:domownik/config/household_config.dart";
import "package:domownik/features/onboarding/api/onboarding_repository.dart";
import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:flutter/widgets.dart";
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

  testWidgets("joins with the code and name typed after switching from the household step", (tester) async {
    final repository = _FakeOnboardingRepository();
    var done = 0;
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () => done++),
      overrides: [
        ...widgetTestOverrides(withHousehold: false),
        onboardingRepositoryProvider.overrideWith(() => repository),
      ],
    );
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    await tester.enterText(find.byType(EditableText).at(0), "2FQ8G4");
    await tester.enterText(find.byType(EditableText).at(1), "Ola");

    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.join.join)));
    await tester.pump();
    expect(repository.joined, [(code: "2FQ8G4", myName: "Ola")]);
    spotText(t.onboarding.join.joining).existsOnce();
    expect(done, 0);

    repository.answer.complete();
    await tester.pump();
    expect(done, 1);
  });

  testWidgets("leaves by itself when the household arrives with sync", (tester) async {
    final states = StreamController<HouseholdState>();
    addTearDown(() => unawaited(states.close()));
    var done = 0;
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () => done++),
      overrides: widgetTestOverrides(household: (_) => states.stream),
    );
    states.add(fixtureHouseholdState(withHousehold: false));
    await tester.pump();
    await tester.pump();
    expect(done, 0);

    states.add(fixtureHouseholdState());
    await tester.pump();
    await tester.pump();
    expect(done, 1);
  });
}

class _FakeOnboardingRepository extends OnboardingRepository {
  final joined = <({String code, String myName})>[];
  final answer = Completer<void>();

  @override
  Future<void> join({required String code, required String myName}) {
    joined.add((code: code, myName: myName));
    return answer.future;
  }
}
