import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../core/barcode_scanner.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../hooks/use_single_run.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/photo_field.dart";
import "../../../providers/attachments_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/medicine_repository.dart";
import "../hooks/use_pack_fill.dart";
import "../models/count_validator.dart";
import "../models/medicine_form.dart";
import "../utils/pack_code.dart";
import "../utils/pack_pieces.dart";
import "barcode_sheet.dart";
import "optional_date_field.dart";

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
  final HouseholdState? household;
  final void Function(Medicine medicine, MedicineHistory history) onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.sheet;
    final medicine = this.medicine;
    final form = MedicineFormForm(
      useFormGroup(
        () => MedicineFormForm.formElements(
          MedicineForm(
            name: medicine?.name ?? "",
            substance: medicine?.substance ?? "",
            strength: medicine?.strength ?? "",
            quantity: medicine?.quantity ?? "",
            location: medicine?.location ?? "",
            notes: medicine?.notes ?? "",
            stock: medicine?.stock?.toString() ?? "",
            wearDays: medicine?.wearDays?.toString() ?? "",
          ),
        ),
      ),
      null,
      null,
    );
    final kind = useState(medicine?.kind ?? this.kind);
    final whose = useState<UuidValue?>(medicine?.memberId ?? (medicine == null ? household?.me?.id : null));
    DateTime? read(DateTime? stored) => stored == null ? null : readDay(stored);
    final expires = useState(read(medicine?.expiresOn));
    final prescription = useState(read(medicine?.prescriptionExpiresOn));
    final earliest = useState(read(medicine?.earliestPurchaseOn));
    final repository = ref.watch(medicineRepositoryProvider.notifier);
    final camera = ref.watch(photoTakerProvider);
    final scanNote = useState<String?>(null);
    final pending = useState<List<PendingAttachment>>([?photo]);
    final diabetes = kind.value == MedicineKind.diabetes;

    String? text(String value) => value.trim().isEmpty ? null : value.trim();
    DateTime? store(DateTime? day) => day == null ? null : storeDay(day);

    final reader = usePhotoReading(ref);

    // What the last photo put in each field: a better photo may correct it, but not what the person typed or the
    // register of medicinal products gave.
    final fromPhoto = useRef(<FormControl<String>, String>{});
    PhotoField<MedicineBoxReading> boxText(
      String label,
      FormControl<String> control,
      String? Function(MedicineBoxReading box) read,
    ) => (
      label: label,
      current: () => control.value,
      fill: (box) {
        final value = read(box);
        final now = control.value ?? "";
        if (value == null || (now.trim().isNotEmpty && now != fromPhoto.value[control])) return false;
        control.value = value;
        fromPhoto.value[control] = value;
        return true;
      },
    );
    // Supplies have no such fields; the kind may change while the photo is read.
    String? ofMedicine(String? value) => kind.value == MedicineKind.medicine ? value : null;

    void readBox(PendingAttachment file) => reader.start<MedicineBoxReading>(
      read: (assistant) => assistant.medicineBox(file),
      fields: [
        boxText(t.nameLabel, form.nameControl, (box) => box.name),
        boxText(t.substanceLabel, form.substanceControl, (box) => ofMedicine(box.substance)),
        boxText(t.strengthLabel, form.strengthControl, (box) => ofMedicine(box.strength)),
        boxText(t.quantityLabel, form.quantityControl, (box) => box.contents),
        boxText(t.stockLabel, form.stockControl, (box) => packPieces(box.contents)?.toString()),
        (
          label: t.expiresLabel,
          current: () => expires.value,
          fill: (box) {
            if (box.expiresOn case final day?) expires.value = readDay(day);
            return box.expiresOn != null;
          },
        ),
      ],
    );

    Future<void> scanBox() async {
      final file = await camera.take();
      if (file == null || !context.mounted) return;
      pending.value = [...pending.value, file];
      readBox(file);
    }

    final applyCode = usePackFill(
      form: form,
      expires: expires,
      note: scanNote,
      findPack: repository.findPack,
      mounted: () => context.mounted,
    );

    Future<void> scanCode() async {
      final code = await BarcodeSheet.show(context);
      if (code != null && context.mounted) await applyCode(code);
    }

    useEffect(() {
      if (photo case final file?) WidgetsBinding.instance.addPostFrameCallback((_) => readBox(file));
      if (code case final code?) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(applyCode(code)));
      return null;
    }, const <Object?>[]);

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final row = (medicine ?? Medicine(name: "", kind: kind.value, createdAt: clock.now().toUtc())).copyWith(
        name: model.name.trim(),
        kind: kind.value,
        substance: text(model.substance),
        strength: text(model.strength),
        quantity: text(model.quantity),
        location: text(model.location),
        notes: text(model.notes),
        memberId: whose.value,
        expiresOn: store(expires.value),
        prescriptionExpiresOn: diabetes ? store(prescription.value) : null,
        earliestPurchaseOn: diabetes ? store(earliest.value) : null,
        stock: parseCount(model.stock),
        wearDays: diabetes ? parseCount(model.wearDays) : null,
        inUseSince: diabetes ? medicine?.inUseSince : null,
      );
      final saved = await repository.save(row);
      final id = saved.id;
      if (id != null) {
        await ref
            .read(attachmentWriterProvider.notifier)
            .addPending(kind: AttachmentOwner.medicine, ownerId: id, pending: pending.value);
      }
      if (context.mounted) Navigator.of(context).pop();
    }

    final saveOnce = useSingleRun(save);

    final presets = context.t.medicine.supplies.presets;
    final me = household?.me;
    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: () => unawaited(saveOnce())),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhotoReadingCard(reading: reader.state, onRetry: reader.retry),
            if (medicine == null && (camera.isSupported || barcodeScannerSupported)) ...[
              if (barcodeScannerSupported) ...[
                AppButton(
                  label: context.t.medicine.barcode.scan,
                  icon: AppIcons.barcode,
                  variant: AppButtonVariant.soft,
                  expand: true,
                  onPressed: () => unawaited(scanCode()),
                ),
                if (camera.isSupported) const Gap(AppSpacing.xs),
              ],
              if (camera.isSupported)
                AppButton(
                  label: t.scan,
                  icon: AppIcons.camera,
                  variant: AppButtonVariant.soft,
                  expand: true,
                  onPressed: () => unawaited(scanBox()),
                ),
              if (scanNote.value case final note?) ...[
                const Gap(AppSpacing.xs),
                Text(note, style: context.typo.secondary),
              ],
              const Gap(AppSpacing.md),
            ],
            Text(t.kindLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: context.t.medicine.tabs.diabetes,
                  icon: AppIcons.drop,
                  selected: diabetes,
                  onTap: () => kind.value = MedicineKind.diabetes,
                ),
                AppChip(
                  label: context.t.medicine.medicines.validTitle,
                  icon: AppIcons.pill,
                  selected: !diabetes,
                  onTap: () => kind.value = MedicineKind.medicine,
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.nameControl, label: t.nameLabel, hint: t.nameHint),
            if (diabetes && medicine == null) ...[
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final name in [
                    presets.insulin,
                    presets.sensors,
                    presets.strips,
                    presets.lancets,
                    presets.needles,
                    presets.infusionSets,
                    presets.patches,
                  ])
                    AppChip(label: name, selected: false, onTap: () => form.nameControl.value = name),
                ],
              ),
            ],
            if (!diabetes) ...[
              const Gap(AppSpacing.md),
              ReactiveAppTextField<String>(
                formControl: form.substanceControl,
                label: t.substanceLabel,
                hint: t.substanceHint,
              ),
              const Gap(AppSpacing.md),
              ReactiveAppTextField<String>(
                formControl: form.strengthControl,
                label: t.strengthLabel,
                hint: t.strengthHint,
              ),
            ],
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.quantityControl,
              label: t.quantityLabel,
              hint: t.quantityHint,
            ),
            const Gap(AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ReactiveAppTextField<String>(
                    formControl: form.stockControl,
                    label: diabetes ? t.stockLabel : t.piecesLabel,
                    hint: t.stockHint,
                    keyboardType: TextInputType.number,
                    validationMessages: {CountValidator.key: (_) => t.countError},
                  ),
                ),
                if (diabetes) ...[
                  const Gap(AppSpacing.sm),
                  Expanded(
                    child: ReactiveAppTextField<String>(
                      formControl: form.wearDaysControl,
                      label: t.wearDaysLabel,
                      hint: t.wearDaysHint,
                      keyboardType: TextInputType.number,
                      validationMessages: {CountValidator.key: (_) => t.countError},
                    ),
                  ),
                ],
              ],
            ),
            ReactiveValueListenableBuilder<String>(
              formControl: form.quantityControl,
              builder: (_, quantity, _) => switch (packPieces(quantity.value)) {
                final pieces? => Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppChip(
                      label: t.addPack(n: pieces),
                      icon: AppIcons.plus,
                      selected: false,
                      onTap: () =>
                          form.stockControl.value = "${(parseCount(form.stockControl.value ?? "") ?? 0) + pieces}",
                    ),
                  ),
                ),
                null => const SizedBox.shrink(),
              },
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.locationControl,
              label: t.locationLabel,
              hint: t.locationHint,
            ),
            const Gap(AppSpacing.md),
            OptionalDateField(
              label: diabetes ? t.batchLabel : t.expiresLabel,
              value: expires.value,
              onChanged: (day) => expires.value = day,
            ),
            if (diabetes) ...[
              const Gap(AppSpacing.md),
              OptionalDateField(
                label: t.prescriptionLabel,
                value: prescription.value,
                onChanged: (day) => prescription.value = day,
              ),
              const Gap(AppSpacing.md),
              OptionalDateField(
                label: t.earliestLabel,
                value: earliest.value,
                onChanged: (day) => earliest.value = day,
              ),
            ],
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: context.t.common.shared,
                  icon: AppIcons.users,
                  selected: whose.value == null,
                  onTap: () => whose.value = null,
                ),
                if (me != null)
                  AppChip(label: me.name, selected: whose.value == me.id, onTap: () => whose.value = me.id),
                for (final other in household?.others ?? const IListConst<Member>([]))
                  AppChip(label: other.name, selected: whose.value == other.id, onTap: () => whose.value = other.id),
              ],
            ),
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
                  Navigator.of(context).pop();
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
