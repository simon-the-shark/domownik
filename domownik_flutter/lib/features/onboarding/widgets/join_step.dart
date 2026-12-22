import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/household_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/onboarding_repository.dart";
import "../hooks/use_leave_when_joined.dart";
import "../models/join_form.dart";
import "entry_step_layout.dart";

/// Joining a household with the code from someone in it.
class JoinStep extends HookConsumerWidget {
  const JoinStep({required this.form, required this.onFound, required this.onJoined, super.key});

  final JoinFormForm form;

  /// Founding a new household instead.
  final VoidCallback onFound;
  final VoidCallback onJoined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    final action = useAsyncAction();
    useLeaveWhenJoined(ref, busy: action.busy, onJoined: onJoined);

    void join() {
      if (!validateForm(form.form)) return;
      final JoinForm(:code, :myName) = form.model;
      final repository = ref.read(onboardingRepositoryProvider.notifier);
      unawaited(action.run(() => repository.join(code: code, myName: myName)));
    }

    return EntryStepLayout(
      title: t.join.title,
      subtitle: t.join.subtitle,
      fields: [
        ReactiveAppTextField<String>(
          formControl: form.codeControl,
          label: t.join.codeLabel,
          hint: t.join.codeHint,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.next,
        ),
        ReactiveAppTextField<String>(
          formControl: form.myNameControl,
          label: t.myNameLabel,
          hint: t.myNameHint,
          autofillHints: const [AutofillHints.givenName],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => join(),
        ),
      ],
      button: action.busy ? t.join.joining : t.join.join,
      onButton: join,
      action: action,
      error: switch (action.error) {
        null => null,
        HouseholdException(reason: HouseholdError.invalidCode) => t.join.errors.invalidCode,
        HouseholdException(reason: HouseholdError.codeUsed) => t.join.errors.codeUsed,
        HouseholdException(reason: HouseholdError.codeExpired) => t.join.errors.codeExpired,
        HouseholdException(reason: HouseholdError.householdFull) => t.join.errors.householdFull(
          max: HouseholdConfig.maxMembers,
        ),
        TimeoutException() => t.join.errors.timeout,
        _ => t.error,
      },
      switchLabel: t.join.back,
      onSwitch: onFound,
    );
  }
}
