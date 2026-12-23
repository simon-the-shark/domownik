import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_icon_button.dart";
import "../models/household_form.dart";
import "../models/join_form.dart";
import "../models/onboarding_step.dart";
import "../widgets/connection_step.dart";
import "../widgets/household_step.dart";
import "../widgets/invite_step.dart";
import "../widgets/join_step.dart";
import "../widgets/ratio_step.dart";
import "../widgets/step_dots.dart";

/// Onboarding in 7 steps: household, invitation, calendars, Cookidoo, ToMojDom, the household e-mail and the ratio.
/// Joining with a code skips the rest. The connection steps show other features' cards, composed in the route; each
/// can be skipped and done later in the settings.
///
/// The screen moves between the steps and keeps what should survive going back; each step runs its own action.
class OnboardingScreen extends HookWidget {
  const OnboardingScreen({
    required this.onDone,
    this.calendarSlot,
    this.cookidooSlot,
    this.apartmentSlot,
    this.mailboxSlot,
    super.key,
  });

  final VoidCallback onDone;

  /// Connecting Google Calendar.
  final Widget? calendarSlot;

  /// The household's Cookidoo account.
  final Widget? cookidooSlot;

  /// The household's ToMojDom account.
  final Widget? apartmentSlot;

  /// The household's e-mail address.
  final Widget? mailboxSlot;

  @override
  Widget build(BuildContext context) {
    final t = context.t.onboarding;
    final step = useState(OnboardingStep.household);
    final householdForm = useFormGroup(() => HouseholdFormForm.formElements(const HouseholdForm()));
    final joinForm = useFormGroup(() => JoinFormForm.formElements(const JoinForm()));
    final inviteCode = useState<String?>(null);
    final ratioA = useState(HouseholdConfig.defaultRatioA);

    VoidCallback goTo(OnboardingStep to) =>
        () => step.value = to;
    final previous = step.value.previous;
    final back = previous == null ? null : goTo(previous);

    return PopScope(
      canPop: back == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back?.call();
      },
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  _TopBar(position: step.value.position, onBack: back),
                  Expanded(
                    child: KeyedSubtree(
                      key: ValueKey(step.value),
                      child: switch (step.value) {
                        OnboardingStep.household => HouseholdStep(
                          form: HouseholdFormForm(householdForm, null, null),
                          onHaveCode: goTo(OnboardingStep.join),
                          onCreated: goTo(OnboardingStep.invite),
                          onJoined: onDone,
                        ),
                        OnboardingStep.join => JoinStep(
                          form: JoinFormForm(joinForm, null, null),
                          onFound: goTo(OnboardingStep.household),
                          onJoined: onDone,
                        ),
                        OnboardingStep.invite => InviteStep(
                          code: inviteCode.value,
                          onCode: (code) => inviteCode.value = code,
                          onNext: goTo(OnboardingStep.calendars),
                        ),
                        OnboardingStep.calendars => ConnectionStep(
                          title: t.calendars.title,
                          subtitle: t.calendars.subtitle,
                          later: t.calendars.later,
                          card: calendarSlot,
                          onNext: goTo(OnboardingStep.cookidoo),
                        ),
                        OnboardingStep.cookidoo => ConnectionStep(
                          title: t.cookidoo.title,
                          subtitle: t.cookidoo.subtitle,
                          later: t.cookidoo.later,
                          card: cookidooSlot,
                          onNext: goTo(OnboardingStep.apartment),
                        ),
                        OnboardingStep.apartment => ConnectionStep(
                          title: t.apartment.title,
                          subtitle: t.apartment.subtitle,
                          later: t.apartment.later,
                          card: apartmentSlot,
                          onNext: goTo(OnboardingStep.mailbox),
                        ),
                        OnboardingStep.mailbox => ConnectionStep(
                          title: t.mailbox.title,
                          subtitle: t.mailbox.subtitle,
                          later: t.mailbox.later,
                          card: mailboxSlot,
                          onNext: goTo(OnboardingStep.ratio),
                        ),
                        OnboardingStep.ratio => RatioStep(
                          ratioA: ratioA.value,
                          onChanged: (value) => ratioA.value = value,
                          onDone: onDone,
                        ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.position, required this.onBack});

  final int position;

  /// Null hides the button.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    return SizedBox(
      height: AppSizes.tap,
      child: Row(
        children: [
          if (onBack != null) ...[
            AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
            const Gap(AppSpacing.md),
          ],
          Expanded(
            child: StepDots(current: position, count: HouseholdConfig.onboardingSteps),
          ),
        ],
      ),
    );
  }
}
