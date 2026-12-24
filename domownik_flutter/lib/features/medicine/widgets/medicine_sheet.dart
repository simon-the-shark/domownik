import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/whole_number_validator.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/date_chip_field.dart";
import "../../../widgets/member_picker.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/medicine_repository.dart";
import "../hooks/use_box_scan.dart";
import "../hooks/use_medicine_form.dart";
import "../models/medicine_form.dart";
import "../utils/pack_code.dart";
import "medicine_stock_fields.dart";

/// Add or edit a medicine or a diabetes supply. Dosage is never asked for nor suggested.
class MedicineSheet extends HookConsumerWidget {
  const MedicineSheet({
    required this.medicine,
    required this.kind,
    required this.household,
    required this.onDeleted,
    this.photo,
    this.code,
    super.key,
  });

  final Medicine? medicine;

  /// A box photo taken before the sheet opened (the camera button): fills the form and is attached on save.
  final PendingAttachment? photo;

  /// A box's barcode read before the sheet opened: its expiry date fills in at once, the rest comes from the register
  /// of medicinal products.
  final PackCode? code;

  /// Section of a new item; an existing one keeps its own.
  final MedicineKind kind;
  final HouseholdState household;
  final void Function(Medicine medicine, MedicineHistory history) onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.sheet;
    final medicine = this.medicine;
    void close() {
      if (context.mounted) Navigator.of(context).pop();
    }

    final editing = useMedicineForm(
      ref,
      medicine: medicine,
      kind: kind,
      me: household.me?.id,
      photo: photo,
      onSaved: close,
    );
    final scan = useBoxScan(ref, editing, photo: photo, code: code);
    final repository = ref.watch(medicineRepositoryProvider.notifier);
    final MedicineEditing(:form, :whose, :pending, :diabetes) = editing;

    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: editing.save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhotoReadingCard(reading: scan.reader.state, onRetry: scan.reader.retry),
            if (medicine == null) _ScanButtons(scan: scan),
            Text(t.kindLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            _KindChips(selected: editing.kind.value, onPick: (kind) => editing.kind.value = kind),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.nameControl, label: t.nameLabel, hint: t.nameHint),
            if (!diabetes)
              _SubstanceFields(form: form)
            else if (medicine == null)
              _SupplyPresets(onPick: (name) => form.nameControl.value = name),
            const Gap(AppSpacing.md),
            MedicineStockFields(form: form, diabetes: diabetes),
            if (diabetes) _InUseSince(wearDays: form.wearDaysControl, day: editing.inUseSince),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.locationControl,
              label: t.locationLabel,
              hint: t.locationHint,
            ),
            const Gap(AppSpacing.md),
            _OptionalDay(label: diabetes ? t.batchLabel : t.expiresLabel, day: editing.expires),
            if (diabetes) ...[
              const Gap(AppSpacing.md),
              _OptionalDay(label: t.prescriptionLabel, day: editing.prescription),
              const Gap(AppSpacing.md),
              _OptionalDay(label: t.earliestLabel, day: editing.earliest),
            ],
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            MemberPicker(household: household, selected: whose.value, onSelected: (value) => whose.value = value),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.notesControl,
              label: t.notesLabel,
              hint: t.notesHint,
              maxLines: 3,
              minLines: 1,
            ),
            const Gap(AppSpacing.sm),
            Text(t.noDosage, style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
            const Gap(AppSpacing.md),
            RecordAttachments(
              kind: AttachmentOwner.medicine,
              ownerId: medicine?.id,
              pending: pending.value,
              onAddPending: (file) => pending.value = [...pending.value, file],
              onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
            ),
            if (medicine != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  close();
                  unawaited(repository.delete(medicine).then((history) => onDeleted(medicine, history)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The barcode and the photo of the box, where the phone has a camera, and how looking up the code went.
class _ScanButtons extends StatelessWidget {
  const _ScanButtons({required this.scan});

  final BoxScan scan;

  @override
  Widget build(BuildContext context) {
    final (reader: _, :note, :photo, :code) = scan;
    if (photo == null && code == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          for (final (icon, label, onPressed) in [
            (AppIcons.barcode, context.t.medicine.barcode.scan, code),
            (AppIcons.camera, context.t.medicine.sheet.scan, photo),
          ])
            if (onPressed != null)
              AppButton(label: label, icon: icon, variant: AppButtonVariant.soft, expand: true, onPressed: onPressed),
          if (note != null) Text(note, style: context.typo.secondary),
        ],
      ),
    );
  }
}

class _KindChips extends StatelessWidget {
  const _KindChips({required this.selected, required this.onPick});

  final MedicineKind selected;
  final ValueChanged<MedicineKind> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    children: [
      for (final (kind, icon, label) in [
        (MedicineKind.diabetes, AppIcons.drop, context.t.medicine.tabs.diabetes),
        (MedicineKind.medicine, AppIcons.pill, context.t.medicine.medicines.validTitle),
      ])
        AppChip(label: label, icon: icon, selected: kind == selected, onTap: () => onPick(kind)),
    ],
  );
}

/// Names of the usual diabetes supplies, for a new one.
class _SupplyPresets extends StatelessWidget {
  const _SupplyPresets({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.supplies.presets;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final name in [t.insulin, t.sensors, t.strips, t.lancets, t.needles, t.infusionSets, t.patches])
            AppChip(label: name, selected: false, onTap: () => onPick(name)),
        ],
      ),
    );
  }
}

/// What only a medicine has.
class _SubstanceFields extends StatelessWidget {
  const _SubstanceFields({required this.form});

  final MedicineFormForm form;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.sheet;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          ReactiveAppTextField<String>(
            formControl: form.substanceControl,
            label: t.substanceLabel,
            hint: t.substanceHint,
          ),
          ReactiveAppTextField<String>(formControl: form.strengthControl, label: t.strengthLabel, hint: t.strengthHint),
        ],
      ),
    );
  }
}

/// When the piece in use was put on: only for a supply worn for a number of days.
class _InUseSince extends StatelessWidget {
  const _InUseSince({required this.wearDays, required this.day});

  final FormControl<String> wearDays;
  final ValueNotifier<DateTime?> day;

  @override
  Widget build(BuildContext context) => ReactiveValueListenableBuilder<String>(
    formControl: wearDays,
    builder: (context, wear, _) => (parseWholeNumber(wear.value ?? "") ?? 0) <= 0
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: _OptionalDay(label: context.t.medicine.sheet.inUseSinceLabel, day: day),
          ),
  );
}

/// A day that can be left out.
class _OptionalDay extends StatelessWidget {
  const _OptionalDay({required this.label, required this.day});

  final String label;
  final ValueNotifier<DateTime?> day;

  @override
  Widget build(BuildContext context) => DateChipField(
    label: label,
    day: day.value,
    onClear: () => day.value = null,
    onChanged: (value) => day.value = value,
  );
}
