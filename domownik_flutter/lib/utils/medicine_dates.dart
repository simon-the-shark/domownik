import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "dates.dart";

/// Days before a medicine's or a batch's expiry date when it starts to show a warning (spec: 30 days).
const medicineExpiryWarningDays = 30;

/// The diabetes supply whose next purchase comes first. Shared: the medicine cabinet and Dziś both lead with it.
Medicine? nextMedicinePurchase(IList<Medicine> medicines) {
  final planned = medicines.where((item) => item.kind == MedicineKind.diabetes && item.nextPurchaseOn != null).toList()
    ..sort((a, b) => a.nextPurchaseOn!.compareTo(b.nextPurchaseOn!));
  return planned.firstOrNull;
}

/// Medicines (not diabetes supplies) past their expiry date.
int expiredMedicineCount(IList<Medicine> medicines) => medicines
    .where((item) => item.kind == MedicineKind.medicine && item.expiresOn != null)
    .where((item) => daysFromToday(readDay(item.expiresOn!)) < 0)
    .length;
