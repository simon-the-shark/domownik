import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../core/logger.dart";
import "../../../i18n/strings.g.dart";
import "../models/medicine_form.dart";
import "../utils/pack_code.dart";
import "../utils/pack_pieces.dart";

/// Fills the medicine form from a box's barcode: the expiry date from the 2D code at once; name, substance, strength
/// and contents from the register of medicinal products ([findPack], online only), each only into an empty field, so
/// nothing typed is lost. A box of separate pieces (5 cartridges) also fills the stock with their number. [note] tells the person what happened.
Future<void> Function(PackCode code) usePackFill({
  required MedicineFormForm form,
  required ValueNotifier<DateTime?> expires,
  required ValueNotifier<String?> note,
  required Future<MedicinePack?> Function(String gtin) findPack,
  required bool Function() mounted,
}) {
  final t = useContext().t.medicine.sheet;

  void fill(FormControl<String> control, String? value) {
    if (value != null && value.isNotEmpty && (control.value ?? "").trim().isEmpty) control.value = value;
  }

  return (code) async {
    if (code.expires case final day?) expires.value = day;
    note.value = t.barcodeLooking;
    final MedicinePack? pack;
    try {
      pack = await findPack(code.gtin);
    } on Exception catch (e, stackTrace) {
      appLogger.info("Looking up a medicine barcode failed", e, stackTrace);
      if (mounted()) note.value = code.expires == null ? t.barcodeOffline : t.barcodeOfflineExpiry;
      return;
    }
    if (!mounted()) return;
    if (pack == null) {
      note.value = code.expires == null ? t.barcodeUnknown : t.barcodeUnknownExpiry;
      return;
    }
    fill(form.nameControl, pack.name);
    fill(form.substanceControl, pack.substance);
    fill(form.strengthControl, [?pack.strength, ?pack.form].join(", "));
    fill(form.quantityControl, pack.contents);
    fill(form.stockControl, packPieces(pack.contents)?.toString());
    note.value = t.barcodeFound;
  };
}
