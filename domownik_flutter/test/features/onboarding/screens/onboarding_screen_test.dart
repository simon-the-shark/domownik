import "dart:async";

import "package:domownik/config/household_config.dart";
import "package:domownik/features/onboarding/api/onboarding_repository.dart";
import "package:domownik/features/onboarding/onboarding.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik_client/domownik_client.dart";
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
    final states = StreamController<HouseholdState>();
    addTearDown(() => unawaited(states.close()));
    var done = 0;
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () => done++),
      overrides: [
        ...widgetTestOverrides(household: (_) => states.stream),
        onboardingRepositoryProvider.overrideWith(() => repository),
      ],
    );
    states.add(fixtureHouseholdState(withHousehold: false));
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    await tester.enterText(find.byType(EditableText).at(0), "2FQ8G4");
    await tester.enterText(find.byType(EditableText).at(1), "Ola");

    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.join.join)));
    await tester.pump();
    expect(repository.joined, [(code: "2FQ8G4", myName: "Ola")]);
    spotText(t.onboarding.join.joining).existsOnce();

    // The household is in the local database a moment before joining finishes.
    states.add(fixtureHouseholdState());
    await tester.pump();
    await tester.pump();
    expect(done, 0);

    repository.answer.complete();
    await tester.pump();
    await tester.pump();
    expect(done, 1);
  });

  testWidgets("Join with only the code typed shows the missing name above the keyboard", (tester) async {
    final repository = _FakeOnboardingRepository();
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () {}),
      overrides: [
        ...widgetTestOverrides(withHousehold: false),
        onboardingRepositoryProvider.overrideWith(() => repository),
      ],
    );
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    final (code, name) = (find.byType(EditableText).at(0), find.byType(EditableText).at(1));
    await tester.showKeyboard(code);
    // An iPhone's keyboard and safe areas.
    tester.view
      ..viewInsets = FakeViewPadding(bottom: 336 * tester.view.devicePixelRatio)
      ..padding = FakeViewPadding(top: 59 * tester.view.devicePixelRatio);
    await tester.enterText(code, "2FQ8G4");
    await tester.pumpAndSettle();
    final button = find.widgetWithText(AppButton, t.onboarding.join.join);
    expect(tester.getTopLeft(name).dy, greaterThan(tester.getTopLeft(button).dy), reason: "the name starts hidden");

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(repository.joined, isEmpty);
    expect(tester.widget<EditableText>(name).focusNode.hasFocus, isTrue);
    final error = tester.getRect(find.text(t.common.validation.required));
    expect(error.bottom, lessThanOrEqualTo(tester.getTopLeft(button).dy));
    expect(error.top, greaterThan(tester.getBottomLeft(name).dy));
  });

  testWidgets("says why the code didn't work and joins again with the same form", (tester) async {
    final repository = _FakeOnboardingRepository();
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () {}),
      overrides: [
        ...widgetTestOverrides(withHousehold: false),
        onboardingRepositoryProvider.overrideWith(() => repository),
      ],
    );
    await act.tap(spot<AppButton>().withChild(spotText(t.onboarding.household.haveCode)));
    await tester.pump();
    await tester.enterText(find.byType(EditableText).at(0), "WRONG1");
    await tester.enterText(find.byType(EditableText).at(1), "Ola");
    // "Done" on the keyboard joins too.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    repository.answer.completeError(HouseholdException(reason: HouseholdError.invalidCode));
    await tester.pumpAndSettle();

    spotText(t.onboarding.join.errors.invalidCode).existsOnce();
    await tester.tap(find.widgetWithText(AppButton, t.onboarding.join.join));
    await tester.pumpAndSettle();
    expect(repository.joined, hasLength(2));
  });

  testWidgets("a founded household goes on to the invitation with a code", (tester) async {
    var done = 0;
    await pumpApp(
      tester,
      OnboardingScreen(onDone: () => done++),
      overrides: [
        ...widgetTestOverrides(withHousehold: false),
        onboardingRepositoryProvider.overrideWith(_FakeOnboardingRepository.new),
        householdActionsProvider.overrideWith(_FakeHouseholdActions.new),
      ],
    );
    await tester.enterText(find.byType(EditableText).at(0), "Dom");
    await tester.enterText(find.byType(EditableText).at(1), "Szymon");
    await tester.tap(find.widgetWithText(AppButton, t.onboarding.household.create));
    await tester.pumpAndSettle();

    spotText(t.onboarding.invite.title).existsOnce();
    spotText("K7Q2PX").existsOnce();
    spot<AppIconButton>().doesNotExist();

    // The rest of the steps, each with the same "next", then the ratio ends onboarding.
    for (final title in [
      t.onboarding.calendars.title,
      t.onboarding.cookidoo.title,
      t.onboarding.apartment.title,
      t.onboarding.mailbox.title,
      t.onboarding.ratio.title,
    ]) {
      await tester.tap(find.widgetWithText(AppButton, t.onboarding.next));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(AppButton, t.onboarding.done));
    await tester.pumpAndSettle();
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

  @override
  Future<void> createHousehold({required String name, required String myName}) async {}
}

class _FakeHouseholdActions extends HouseholdActions {
  @override
  Future<String> createInvite() async => "K7Q2PX";

  @override
  Future<void> setFirstRatio(int ratioA) async {}
}
