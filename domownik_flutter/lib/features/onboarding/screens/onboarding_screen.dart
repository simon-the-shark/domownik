import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/oczko.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/onboarding_repository.dart";
import "../models/household_form.dart";
import "../models/join_form.dart";
import "../widgets/step_dots.dart";

enum _Step { household, join, invite, calendars, cookidoo, ratio }

/// Onboarding in 5 steps: household, invitation, calendars, Cookidoo, ratio. Joining with a code skips the rest.
class OnboardingScreen extends HookConsumerWidget {
  const OnboardingScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    final step = useState(_Step.household);
    final action = useAsyncAction();
    final householdForm = HouseholdFormForm(
      useFormGroup(() => HouseholdFormForm.formElements(const HouseholdForm())),
      null,
      null,
    );
    final joinForm = JoinFormForm(useFormGroup(() => JoinFormForm.formElements(const JoinForm())), null, null);
    final inviteCode = useState<String?>(null);
    final ratioA = useState(HouseholdConfig.defaultRatioA);
    final repository = ref.watch(onboardingRepositoryProvider.notifier);

    Future<void> loadInvite() async {
      final ok = await action.run(() async => inviteCode.value = await repository.createInvite());
      if (!ok) inviteCode.value = null;
    }

    void next(_Step to) {
      step.value = to;
      if (to == _Step.invite && inviteCode.value == null) unawaited(loadInvite());
    }

    // The household exists once the invite step shows, so there's no way back to creating it from there.
    final previous = switch (step.value) {
      _Step.join => _Step.household,
      _Step.calendars => _Step.invite,
      _Step.cookidoo => _Step.calendars,
      _Step.ratio => _Step.cookidoo,
      _Step.household || _Step.invite => null,
    };
    final back = previous == null ? null : () => next(previous);

    final (index, title, subtitle, body, button, onButton) = switch (step.value) {
      _Step.household => (
        0,
        t.household.title,
        t.household.subtitle,
        Column(
          children: [
            ReactiveAppTextField<String>(
              formControl: householdForm.householdNameControl,
              label: t.household.nameLabel,
              hint: t.household.nameHint,
              textInputAction: TextInputAction.next,
            ),
            const Gap(AppSpacing.lg),
            ReactiveAppTextField<String>(
              formControl: householdForm.myNameControl,
              label: t.myNameLabel,
              hint: t.myNameHint,
              autofillHints: const [AutofillHints.givenName],
              textInputAction: TextInputAction.done,
            ),
            const Gap(AppSpacing.md),
            AppButton(label: t.household.haveCode, onPressed: () => next(_Step.join), variant: AppButtonVariant.text),
          ],
        ),
        t.household.create,
        () {
          householdForm.form.markAllAsTouched();
          if (!householdForm.form.valid) return;
          final model = householdForm.model;
          unawaited(
            action
                .run(() => repository.createHousehold(name: model.householdName, myName: model.myName))
                .then((ok) => ok ? next(_Step.invite) : null),
          );
        },
      ),
      _Step.join => (
        0,
        t.join.title,
        t.join.subtitle,
        Column(
          children: [
            ReactiveAppTextField<String>(
              formControl: joinForm.codeControl,
              label: t.join.codeLabel,
              hint: t.join.codeHint,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
            ),
            const Gap(AppSpacing.lg),
            ReactiveAppTextField<String>(
              formControl: joinForm.myNameControl,
              label: t.myNameLabel,
              hint: t.myNameHint,
              autofillHints: const [AutofillHints.givenName],
            ),
            const Gap(AppSpacing.md),
            AppButton(label: t.join.back, onPressed: () => next(_Step.household), variant: AppButtonVariant.text),
          ],
        ),
        t.join.join,
        () {
          joinForm.form.markAllAsTouched();
          if (!joinForm.form.valid) return;
          final model = joinForm.model;
          unawaited(
            action
                .run(() => repository.join(code: model.code, myName: model.myName))
                .then((ok) => ok ? onDone() : null),
          );
        },
      ),
      _Step.invite => (
        1,
        t.invite.title,
        t.invite.subtitle,
        _InviteCode(code: inviteCode.value, onRetry: loadInvite),
        t.next,
        () => next(_Step.calendars),
      ),
      _Step.calendars => (
        2,
        t.calendars.title,
        t.calendars.subtitle,
        _Later(text: t.calendars.later),
        t.next,
        () => next(_Step.cookidoo),
      ),
      _Step.cookidoo => (
        3,
        t.cookidoo.title,
        t.cookidoo.subtitle,
        _Later(text: t.cookidoo.later),
        t.next,
        () => next(_Step.ratio),
      ),
      _Step.ratio => (
        4,
        t.ratio.title,
        t.ratio.subtitle,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatRatio(ratioA.value), style: context.typo.amount.copyWith(color: context.appColors.cobalt)),
            const Gap(AppSpacing.md),
            AppSegmentedControl<int>(
              segments: [for (final preset in HouseholdConfig.ratioPresets) (preset, formatRatio(preset))],
              selected: ratioA.value,
              onChanged: (value) => ratioA.value = value,
            ),
            const Gap(AppSpacing.md),
            Text(t.ratio.hint, style: context.typo.secondary),
          ],
        ),
        t.done,
        () => unawaited(action.run(() => repository.setRatio(ratioA.value)).then((ok) => ok ? onDone() : null)),
      ),
    };

    final c = context.appColors;
    return PopScope(
      canPop: back == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back?.call();
      },
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: AppSizes.tap,
                child: Row(
                  children: [
                    if (back != null) ...[
                      AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: back),
                      const Gap(AppSpacing.md),
                    ],
                    Expanded(
                      child: StepDots(current: index, count: HouseholdConfig.onboardingSteps),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (index == 0) ...[
                        const Align(alignment: Alignment.centerLeft, child: Oczko()),
                        const Gap(AppSpacing.xl),
                      ],
                      Semantics(header: true, child: Text(title, style: context.typo.screenTitle)),
                      const Gap(AppSpacing.sm),
                      Text(subtitle, style: context.typo.body.copyWith(color: c.inkMuted)),
                      const Gap(AppSpacing.xl),
                      body,
                    ],
                  ),
                ),
              ),
              if (action.error case final error?) ...[
                Text(
                  switch (error) {
                    HouseholdException(reason: HouseholdError.invalidCode) => t.join.errors.invalidCode,
                    HouseholdException(reason: HouseholdError.codeUsed) => t.join.errors.codeUsed,
                    HouseholdException(reason: HouseholdError.codeExpired) => t.join.errors.codeExpired,
                    HouseholdException(reason: HouseholdError.householdFull) => t.join.errors.householdFull(
                      max: HouseholdConfig.maxMembers,
                    ),
                    _ => t.error,
                  },
                  style: context.typo.secondary.copyWith(color: c.danger),
                  textAlign: TextAlign.center,
                ),
                const Gap(AppSpacing.md),
              ],
              AppButton(label: button, onPressed: action.busy ? null : onButton, expand: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _InviteCode extends StatelessWidget {
  const _InviteCode({required this.code, required this.onRetry});

  final String? code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t.onboarding.invite;
    final code = this.code;
    return AppCard(
      color: context.appColors.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.codeLabel, style: context.typo.secondary.copyWith(color: context.appColors.onCobaltSoft)),
          const Gap(AppSpacing.xs),
          Text(code ?? "······", style: context.typo.amount.copyWith(color: context.appColors.cobalt)),
          const Gap(AppSpacing.md),
          if (code != null)
            AppButton(
              label: t.copy,
              icon: AppIcons.copy,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            )
          else
            AppButton(label: t.retry, variant: AppButtonVariant.soft, size: AppButtonSize.small, onPressed: onRetry),
          const Gap(AppSpacing.md),
          Text(t.validity, style: context.typo.caption.copyWith(color: context.appColors.onCobaltSoft)),
        ],
      ),
    );
  }
}

class _Later extends StatelessWidget {
  const _Later({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => AppCard(child: Text(text, style: context.typo.body));
}
