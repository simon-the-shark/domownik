import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/validate_form.dart";
import "../api/medicine_repository.dart";
import "../models/medicine_form.dart";
import "../utils/medicine_row.dart";

/// The medicine form as it stands: the typed texts, what is picked, and saving both. The days are local dates.
class MedicineEditing {
  const MedicineEditing._({
    required this.form,
    required this.kind,
    required this.whose,
    required this.expires,
    required this.prescription,
    required this.earliest,
    required this.inUseSince,
    required this.pending,
    required this.save,
  });

  final MedicineFormForm form;
  final ValueNotifier<MedicineKind> kind;
  final ValueNotifier<UuidValue?> whose;
  final ValueNotifier<DateTime?> expires;

  /// When the prescription ends.
  final ValueNotifier<DateTime?> prescription;

  /// The earliest day of the next purchase.
  final ValueNotifier<DateTime?> earliest;

  /// The day the piece in use was put on.
  final ValueNotifier<DateTime?> inUseSince;

  /// Files that wait for the medicine to be saved.
  final ValueNotifier<List<PendingAttachment>> pending;
  final VoidCallback save;

  /// A diabetes supply, which has a prescription and is worn; a medicine has a substance and a strength.
  bool get diabetes => kind.value == MedicineKind.diabetes;
}

/// The state of the medicine form: a new item of [kind] belonging to [me], also one with a [photo], or [medicine].
/// [onSaved] runs once it is stored.
MedicineEditing useMedicineForm(
  WidgetRef ref, {
  required Medicine? medicine,
  required MedicineKind kind,
  required UuidValue? me,
  required PendingAttachment? photo,
  required VoidCallback onSaved,
}) {
  final form = MedicineFormForm(
    useFormGroup(() => MedicineFormForm.formElements(medicine == null ? const MedicineForm() : _textsOf(medicine))),
    null,
    null,
  );
  final picked = useState(medicine?.kind ?? kind);
  final whose = useState(medicine == null ? me : medicine.memberId);
  final expires = useState(_read(medicine?.expiresOn));
  final prescription = useState(_read(medicine?.prescriptionExpiresOn));
  final earliest = useState(_read(medicine?.earliestPurchaseOn));
  final inUseSince = useState(_read(medicine?.inUseSince));
  final pending = useState<List<PendingAttachment>>([?photo]);

  final save = useSave(() async {
    if (!validateForm(form.form)) return;
    final row = medicineRow(
      medicine,
      form: form.model,
      kind: picked.value,
      memberId: whose.value,
      expires: expires.value,
      prescriptionExpires: prescription.value,
      earliestPurchase: earliest.value,
      inUseSince: inUseSince.value,
    );
    final saved = await ref.read(medicineRepositoryProvider.notifier).save(row, before: medicine);
    if (saved.id case final id?) {
      await ref
          .read(attachmentWriterProvider.notifier)
          .addPending(kind: AttachmentOwner.medicine, ownerId: id, pending: pending.value);
    }
    onSaved();
  });

  return MedicineEditing._(
    form: form,
    kind: picked,
    whose: whose,
    expires: expires,
    prescription: prescription,
    earliest: earliest,
    inUseSince: inUseSince,
    pending: pending,
    save: save,
  );
}

DateTime? _read(DateTime? stored) => stored == null ? null : readDay(stored);

MedicineForm _textsOf(Medicine medicine) => MedicineForm(
  name: medicine.name,
  substance: medicine.substance ?? "",
  strength: medicine.strength ?? "",
  quantity: medicine.quantity ?? "",
  location: medicine.location ?? "",
  notes: medicine.notes ?? "",
  stock: medicine.stock?.toString() ?? "",
  wearDays: medicine.wearDays?.toString() ?? "",
);
