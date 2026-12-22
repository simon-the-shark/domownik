import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/dates.dart";
import "../../../utils/medicine_dates.dart";

/// Orders medicines by the expiry date, the ones without one last.
int byExpiry(Medicine a, Medicine b) => switch ((a.expiresOn, b.expiresOn)) {
  (final a?, final b?) => a.compareTo(b),
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
};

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

/// When the unit in use has to be changed and whether the stock lasts until the next purchase.
typedef SupplyForecast = ({DateTime? changeOn, DateTime? runsOutOn, int shortDays});

/// Forecast from the stock and the wear time of one unit (e.g. 14 days per sensor).
/// `shortDays` counts the days without supply before the next purchase (0 when it lasts).
SupplyForecast supplyForecast(Medicine medicine) {
  final wear = medicine.wearDays;
  if (wear == null || wear <= 0) return (changeOn: null, runsOutOn: null, shortDays: 0);
  final since = medicine.inUseSince;
  final changeOn = since == null ? null : addDays(readDay(since), wear);
  final stock = medicine.stock;
  if (stock == null) return (changeOn: changeOn, runsOutOn: null, shortDays: 0);
  final runsOutOn = addDays(changeOn ?? today(), stock * wear);
  final next = medicine.nextPurchaseOn;
  final short = next == null ? 0 : daysFromToday(readDay(next)) - daysFromToday(runsOutOn);
  return (changeOn: changeOn, runsOutOn: runsOutOn, shortDays: short > 0 ? short : 0);
}
