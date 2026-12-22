import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/household_name_form.dart";

/// Renames the household. A local write: the others get the new name on the next sync.
class HouseholdNameSheet extends HookConsumerWidget {
  const HouseholdNameSheet({required this.name, super.key});

  /// The current name.
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.household;
    final form = HouseholdNameFormForm(
      useFormGroup(() => HouseholdNameFormForm.formElements(HouseholdNameForm(name: name))),
      null,
      null,
    );

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      await ref.read(householdActionsProvider.notifier).rename(form.model.name);
      if (context.mounted) Navigator.of(context).pop();
    });

    return ReactiveForm(
      formGroup: form.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ReactiveAppTextField<String>(
            formControl: form.nameControl,
            label: t.nameLabel,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => save(),
          ),
          const Gap(AppSpacing.lg),
          AppButton(label: context.t.common.save, expand: true, onPressed: save),
        ],
      ),
    );
  }
}
