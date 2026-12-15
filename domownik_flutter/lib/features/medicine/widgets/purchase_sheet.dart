import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/medicine_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/count_validator.dart";
import "../models/purchase_form.dart";

/// What the purchase sheet hands back to the screen, which writes it and offers undo.
typedef PurchaseInput = ({Medicine medicine, DateTime purchasedOn, int coverageDays, String? quantity, int? units});

/// Record a purchase of a diabetes supply: which one, when, for how long and how much.
class PurchaseSheet extends HookWidget {
  const PurchaseSheet({required this.supplies, required this.initial, required this.onSave, super.key});

  /// Diabetes supplies to choose from (not empty).
  final List<Medicine> supplies;
  final Medicine initial;
  final ValueChanged<PurchaseInput> onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.purchase;
    final form = PurchaseFormForm(
      useFormGroup(() => PurchaseFormForm.formElements(PurchaseForm(quantity: initial.quantity ?? ""))),
      null,
      null,
    );
    final selected = useState(initial);
    final day = useState(today());
    final months = useState(MedicineConfig.coverageMonths.first);

    void pick(Medicine medicine) {
      selected.value = medicine;
      form.quantityControl.value = medicine.quantity ?? "";
    }

    void save() {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final quantity = form.model.quantity.trim();
      onSave((
        medicine: selected.value,
        purchasedOn: day.value,
        coverageDays: months.value * MedicineConfig.daysPerMonth,
        quantity: quantity.isEmpty ? null : quantity,
        units: parseCount(form.model.units),
      ));
      Navigator.of(context).pop();
    }

    return AppSheetBody(
      footer: AppButton(label: t.title, expand: true, onPressed: save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.itemLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final medicine in supplies)
                  AppChip(
                    label: medicine.name,
                    selected: medicine.id == selected.value.id,
                    onTap: () => pick(medicine),
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.dateLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              children: [
                AppChip(
                  label: formatDay(day.value),
                  icon: AppIcons.calendarBlank,
                  selected: true,
                  onTap: () => unawaited(
                    showAppDatePicker(context, initial: day.value).then((picked) {
                      if (picked != null) day.value = picked;
                    }),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.coverageLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final value in MedicineConfig.coverageMonths)
                  AppChip(
                    label: t.months(n: value),
                    selected: months.value == value,
                    onTap: () => months.value = value,
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.quantityControl,
              label: t.quantityLabel,
              hint: t.quantityHint,
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.unitsControl,
              label: t.unitsLabel,
              hint: t.unitsHint,
              keyboardType: TextInputType.number,
              validationMessages: {CountValidator.key: (_) => context.t.medicine.sheet.countError},
            ),
          ],
        ),
      ),
    );
  }
}
