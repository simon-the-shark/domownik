import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/onboarding_repository.dart";
import "../hooks/use_leave_when_joined.dart";
import "../models/household_form.dart";
import "entry_step_layout.dart";

/// Founding a household.
class HouseholdStep extends HookConsumerWidget {
  const HouseholdStep({
    required this.form,
    required this.onHaveCode,
    required this.onCreated,
    required this.onJoined,
    super.key,
  });

  final HouseholdFormForm form;
  final VoidCallback onHaveCode;
  final VoidCallback onCreated;

  /// The household of this account arrived by itself, there's nothing to found.
  final VoidCallback onJoined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    final action = useAsyncAction();
    useLeaveWhenJoined(ref, busy: action.busy, onJoined: onJoined);

    Future<void> create() async {
      if (!validateForm(form.form)) return;
      final HouseholdForm(:householdName, :myName) = form.model;
      final repository = ref.read(onboardingRepositoryProvider.notifier);
      if (await action.run(() => repository.createHousehold(name: householdName, myName: myName))) onCreated();
    }

    return EntryStepLayout(
      title: t.household.title,
      subtitle: t.household.subtitle,
      fields: [
        ReactiveAppTextField<String>(
          formControl: form.householdNameControl,
          label: t.household.nameLabel,
          hint: t.household.nameHint,
          textInputAction: TextInputAction.next,
        ),
        ReactiveAppTextField<String>(
          formControl: form.myNameControl,
          label: t.myNameLabel,
          hint: t.myNameHint,
          autofillHints: const [AutofillHints.givenName],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => unawaited(create()),
        ),
      ],
      button: action.busy ? t.household.creating : t.household.create,
      onButton: () => unawaited(create()),
      action: action,
      error: switch (action.error) {
        null => null,
        HouseholdException(reason: HouseholdError.foundingClosed) => t.household.foundingClosed,
        _ => t.error,
      },
      switchLabel: t.household.haveCode,
      onSwitch: onHaveCode,
    );
  }
}
