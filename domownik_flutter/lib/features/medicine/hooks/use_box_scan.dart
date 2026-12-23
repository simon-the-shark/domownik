import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../core/barcode_scanner.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/photo_field.dart";
import "../../../utils/dates.dart";
import "../api/medicine_repository.dart";
import "../utils/pack_code.dart";
import "../utils/pack_pieces.dart";
import "../widgets/barcode_sheet.dart";
import "use_medicine_form.dart";
import "use_pack_fill.dart";

/// Filling the medicine form from its box. `photo` and `code` start the camera and are null where there is none;
/// `note` says how looking up the barcode went.
typedef BoxScan = ({PhotoReader reader, String? note, VoidCallback? photo, VoidCallback? code});

/// Reads the medicine from its box: a [photo] or a [code] from before the form opened right away, others when the
/// person takes them. Photos are attached, too.
BoxScan useBoxScan(
  WidgetRef ref,
  MedicineEditing editing, {
  required PendingAttachment? photo,
  required PackCode? code,
}) {
  final MedicineEditing(:form, :expires, :pending) = editing;
  final context = ref.context;
  final camera = ref.watch(photoTakerProvider);
  final readBox = _useBoxPhoto(ref, editing);
  final note = useState<String?>(null);
  final applyCode = usePackFill(
    form: form,
    expires: expires,
    note: note,
    findPack: ref.watch(medicineRepositoryProvider.notifier).findPack,
    mounted: () => context.mounted,
  );

  Future<void> takePhoto() async {
    final file = await camera.take();
    if (file == null || !context.mounted) return;
    pending.value = [...pending.value, file];
    readBox.read(file);
  }

  Future<void> scanCode() async {
    final code = await BarcodeSheet.show(context);
    if (code != null && context.mounted) await applyCode(code);
  }

  useEffect(() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (photo != null) readBox.read(photo);
      if (code != null) unawaited(applyCode(code));
    });
    return null;
  }, const []);

  return (
    reader: readBox.reader,
    note: note.value,
    photo: camera.isSupported ? () => unawaited(takePhoto()) : null,
    code: barcodeScannerSupported ? () => unawaited(scanCode()) : null,
  );
}

/// Fills the form from photos of the box.
({PhotoReader reader, void Function(PendingAttachment file) read}) _useBoxPhoto(
  WidgetRef ref,
  MedicineEditing editing,
) {
  final MedicineEditing(:form, :kind, :expires) = editing;
  final reader = usePhotoReading(ref);
  // What the last photo put in each field: a better photo may correct it, but not what the person typed or the
  // register of medicinal products gave.
  final fromPhoto = useRef(<FormControl<String>, String>{});

  PhotoField<MedicineBoxReading> text(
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

  void read(PendingAttachment file) {
    final t = ref.context.t.medicine.sheet;
    reader.start<MedicineBoxReading>(
      read: (assistant) => assistant.medicineBox(file),
      fields: [
        text(t.nameLabel, form.nameControl, (box) => box.name),
        text(t.substanceLabel, form.substanceControl, (box) => ofMedicine(box.substance)),
        text(t.strengthLabel, form.strengthControl, (box) => ofMedicine(box.strength)),
        text(t.quantityLabel, form.quantityControl, (box) => box.contents),
        text(t.stockLabel, form.stockControl, (box) => packPieces(box.contents)?.toString()),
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
  }

  return (reader: reader, read: read);
}
