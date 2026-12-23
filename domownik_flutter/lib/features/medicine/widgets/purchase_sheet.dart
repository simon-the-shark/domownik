import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/medicine_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/validate_form.dart";
import "../../../utils/whole_number_validator.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/purchase_form.dart";

/// What the purchase sheet hands back to the screen, which writes it and offers undo.
typedef PurchaseInput = ({
  Medicine medicine,
  DateTime purchasedOn,
  int coverageDays,
  String? quantity,
  int? units,
  String? externalRef,
});

/// A purchase read from somewhere else (a Diabetyk24 order) for the person to check: day, pieces, coverage and
/// the reference that keeps it from being imported twice.
typedef PurchasePrefill = ({DateTime purchasedOn, int? units, int? coverageDays, String externalRef});

/// Record a purchase of a diabetes supply: which one, when, for how long and how much.
class PurchaseSheet extends HookWidget {
  const PurchaseSheet({required this.supplies, required this.initial, required this.onSave, this.prefill, super.key});

  /// Diabetes supplies to choose from (not empty).
  final List<Medicine> supplies;
  final Medicine initial;
  final Future<void> Function(PurchaseInput input) onSave;
  final PurchasePrefill? prefill;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.purchase;
    final form = PurchaseFormForm(
      useFormGroup(
        () => PurchaseFormForm.formElements(
          PurchaseForm(quantity: initial.quantity ?? "", units: prefill?.units?.toString() ?? ""),
        ),
      ),
      null,
      null,
    );
    final selected = useState(initial);
    final day = useState(prefill?.purchasedOn ?? today());
    // Coverage in days: a month preset, or what an order covers (5 sensors of 7 days: 35).
    final days = useState(prefill?.coverageDays ?? MedicineConfig.coverageMonths.first * MedicineConfig.daysPerMonth);
    final presets = [for (final months in MedicineConfig.coverageMonths) months * MedicineConfig.daysPerMonth];
    final exact = prefill?.coverageDays;

    void pick(Medicine medicine) {
      selected.value = medicine;
      form.quantityControl.value = medicine.quantity ?? "";
    }

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      await onSave((
        medicine: selected.value,
        purchasedOn: day.value,
        coverageDays: days.value,
        quantity: form.model.quantity.blankToNull,
        units: parseWholeNumber(form.model.units),
        externalRef: prefill?.externalRef,
      ));
      if (context.mounted) Navigator.of(context).pop();
    });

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
              runSpacing: AppSpacing.xs,
              children: [
                if (exact != null && exact > 0 && !presets.contains(exact))
                  AppChip(
                    label: t.days(n: exact),
                    selected: days.value == exact,
                    onTap: () => days.value = exact,
                  ),
                for (final (index, value) in presets.indexed)
                  AppChip(
                    label: t.months(n: MedicineConfig.coverageMonths[index]),
                    selected: days.value == value,
                    onTap: () => days.value = value,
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
              validationMessages: {WholeNumberValidator.key: (_) => context.t.medicine.sheet.countError},
            ),
          ],
        ),
      ),
    );
  }
}
