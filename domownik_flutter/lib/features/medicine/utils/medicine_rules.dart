import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/dates.dart";
import "../../../utils/medicine_dates.dart";

/// How a medicine's (or a batch's) expiry date looks today.
enum ExpiryState { ok, soon, expired }

ExpiryState expiryState(DateTime? expiresOn) {
  if (expiresOn == null) return ExpiryState.ok;
  final days = daysFromToday(readDay(expiresOn));
  if (days < 0) return ExpiryState.expired;
  return days <= medicineExpiryWarningDays ? ExpiryState.soon : ExpiryState.ok;
}

/// The diabetes supply whose prescription or order ends first, if that is within the warning window (or past).
Medicine? endingPrescription(IList<Medicine> medicines) {
  final ending =
      medicines
          .where((item) => item.kind == MedicineKind.diabetes && item.prescriptionExpiresOn != null)
          .where((item) => daysFromToday(readDay(item.prescriptionExpiresOn!)) <= medicineExpiryWarningDays)
          .toList()
        ..sort((a, b) => a.prescriptionExpiresOn!.compareTo(b.prescriptionExpiresOn!));
  return ending.firstOrNull;
}

/// Share of the last purchase still left (1 = just bought, 0 = time for the next one), or null when unknown.
double? supplyLeft(Medicine medicine, MedicinePurchase? lastPurchase) {
  final next = medicine.nextPurchaseOn;
  if (next == null || lastPurchase == null || lastPurchase.coverageDays <= 0) return null;
  return (daysFromToday(readDay(next)) / lastPurchase.coverageDays).clamp(0, 1).toDouble();
}

/// Search by name, active substance and the household's own notes, ignoring case.
bool matchesMedicine(Medicine medicine, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  return [medicine.name, ?medicine.substance, ?medicine.notes].any((field) => field.toLowerCase().contains(needle));
}

/// Batch expiry as printed on the box: "03.2027".
String formatBatch(DateTime expiresOn) {
  final day = readDay(expiresOn);
  return "${day.month.toString().padLeft(2, "0")}.${day.year}";
}
