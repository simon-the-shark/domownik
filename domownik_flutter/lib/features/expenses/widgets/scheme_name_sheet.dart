import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/scheme_form.dart";

/// Asks for the name of a new split scheme; pops with it.
class SchemeNameSheet extends HookWidget {
  const SchemeNameSheet({required this.initial, required this.summary, super.key});

  /// Suggested name (the store).
  final String initial;

  /// What the scheme will remember, e.g. "Rossmann · tylko Ola · kosmetyki".
  final String summary;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.ratios;
    final form = SchemeFormForm(useFormGroup(() => SchemeFormForm.formElements(SchemeForm(name: initial))), null, null);

    void save() {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      Navigator.of(context).pop(form.model.name.trim());
    }

    return ReactiveForm(
      formGroup: form.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(summary, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          ReactiveAppTextField<String>(
            formControl: form.nameControl,
            label: t.schemeNameLabel,
            hint: t.schemeNameHint,
            autofocus: true,
          ),
          const Gap(AppSpacing.lg),
          AppButton(label: context.t.common.save, expand: true, onPressed: save),
        ],
      ),
    );
  }
}
