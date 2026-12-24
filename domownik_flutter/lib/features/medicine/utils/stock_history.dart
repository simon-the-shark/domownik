import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";

/// The id of the purchase imported from the order line [externalRef]: the same on both phones, so a line recorded on
/// both while offline is one purchase after the sync.
UuidValue importedPurchaseId(UuidValue medicineId, String externalRef) =>
    const Uuid().v5obj(medicineId.uuid, externalRef);

/// The day a purchase runs out, as it is stored.
DateTime coveredUntil(DateTime purchasedOn, int coverageDays) => storeDay(addDays(purchasedOn, coverageDays));

/// [medicine] after a purchase: the next one falls when this one runs out. With [keepLater] (a newer purchase is
/// recorded already) the next one is never moved forward in time. Its pieces count by themselves (`currentStock`).
///
/// "Najwcześniej od" was about this purchase, so it is cleared unless it lies after [purchasedOn]: then it was typed in
/// for the next one already.
Medicine withPurchase(
  Medicine medicine, {
  required DateTime purchasedOn,
  required int coverageDays,
  required bool keepLater,
  String? quantity,
}) {
  final next = coveredUntil(purchasedOn, coverageDays);
  final previous = medicine.nextPurchaseOn;
  final bought = medicine.copyWith(
    nextPurchaseOn: keepLater && previous != null && previous.isAfter(next) ? previous : next,
    quantity: quantity ?? medicine.quantity,
  );
  final earliest = medicine.earliestPurchaseOn;
  if (earliest != null && !earliest.isAfter(storeDay(purchasedOn))) bought.earliestPurchaseOn = null;
  return bought;
}

/// [medicine] without a purchase recorded by mistake: when it decided about the next purchase, the [others] do. Pieces
/// that are already in an old stock number ([inOldStock]) leave it.
Medicine withoutPurchase(Medicine medicine, MedicinePurchase purchase, Iterable<MedicinePurchase> others) {
  DateTime until(MedicinePurchase purchase) => coveredUntil(readDay(purchase.purchasedOn), purchase.coverageDays);
  final rest = medicine.copyWith();
  if (medicine.stock case final stock? when inOldStock(medicine, purchase.createdAt)) {
    rest.stock = math.max(0, stock - (purchase.units ?? 0));
  }
  if (medicine.nextPurchaseOn == until(purchase)) rest.nextPurchaseOn = _latest(others.map(until));
  return rest;
}

/// [medicine] without a use recorded by mistake: when this one was in use, the one before it is. A piece missing from
/// an old stock number ([inOldStock]) is back in it.
Medicine withoutUsage(Medicine medicine, MedicineUsage usage, Iterable<MedicineUsage> others) {
  final rest = medicine.copyWith();
  if (medicine.stock case final stock? when inOldStock(medicine, usage.createdAt)) rest.stock = stock + 1;
  if (medicine.inUseSince == usage.usedOn) rest.inUseSince = _latest(others.map((other) => other.usedOn));
  return rest;
}

/// Whether a purchase or a use recorded at [createdAt] is already in the stock number of [medicine]: one from before the
/// times were kept, with nobody having counted since. A later count says what is there whatever was recorded before it.
bool inOldStock(Medicine medicine, DateTime? createdAt) => createdAt == null && medicine.stockCountedAt == null;

DateTime? _latest(Iterable<DateTime> days) => days.isEmpty ? null : days.reduce((a, b) => b.isAfter(a) ? b : a);
