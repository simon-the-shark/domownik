import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/expense_form.dart";

/// Asks for this month's real amount of a variable charge (electricity); pops with it in grosze.
class ChargeAmountSheet extends HookWidget {
  const ChargeAmountSheet({required this.initial, super.key});

  /// The charge's approximate amount, in grosze.
  final int initial;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final form = ExpenseFormForm(
      useFormGroup(() => ExpenseFormForm.formElements(ExpenseForm(amount: formatMoneyInput(initial)))),
      null,
      null,
    );

    void save() {
      if (!form.amountControl.valid) {
        form.amountControl.markAsTouched();
        return;
      }
      Navigator.of(context).pop(parseMoney(form.amountControl.value ?? ""));
    }

    return ReactiveForm(
      formGroup: form.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ReactiveAppTextField<String>(
            formControl: form.amountControl,
            label: t.expenses.edit.amountLabel,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            validationMessages: {AmountValidator.key: (_) => t.common.validation.amount},
          ),
          const Gap(AppSpacing.lg),
          AppButton(label: t.expenses.due.add, expand: true, onPressed: save),
        ],
      ),
    );
  }
}
