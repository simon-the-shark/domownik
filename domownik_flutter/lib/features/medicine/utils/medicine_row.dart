import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/whole_number_validator.dart";
import "../models/medicine_form.dart";

/// The row to save from the form: [before] with its changes, or a new item. The days are local dates. What only a
/// diabetes supply has (prescription, purchases, wear) is cleared for the other medicines.
Medicine medicineRow(
  Medicine? before, {
  required MedicineForm form,
  required MedicineKind kind,
  required UuidValue? memberId,
  required DateTime? expires,
  required DateTime? prescriptionExpires,
  required DateTime? earliestPurchase,
  required DateTime? inUseSince,
}) {
  DateTime? store(DateTime? day) => day == null ? null : storeDay(day);
  final diabetes = kind == MedicineKind.diabetes;
  final row = (before ?? Medicine(name: "", kind: kind, createdAt: clock.now().toUtc())).copyWith(
    name: form.name.trim(),
    kind: kind,
    substance: form.substance.blankToNull,
    strength: form.strength.blankToNull,
    quantity: form.quantity.blankToNull,
    location: form.location.blankToNull,
    notes: form.notes.blankToNull,
    memberId: memberId,
    expiresOn: store(expires),
    prescriptionExpiresOn: diabetes ? store(prescriptionExpires) : null,
    earliestPurchaseOn: diabetes ? store(earliestPurchase) : null,
    stock: parseWholeNumber(form.stock),
    wearDays: diabetes ? parseWholeNumber(form.wearDays) : null,
    inUseSince: diabetes ? store(inUseSince) : null,
  );
  if (!diabetes) row.nextPurchaseOn = null;
  return row;
}
