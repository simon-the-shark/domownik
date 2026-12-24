import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";

/// The id of the purchase imported from the order line [externalRef]: the same on both phones, so a line recorded on
/// both while offline is one purchase after the sync.
UuidValue importedPurchaseId(UuidValue medicineId, String externalRef) =>
    const Uuid().v5obj(medicineId.uuid, externalRef);

/// The day a purchase runs out, as it is stored.
DateTime coveredUntil(DateTime purchasedOn, int coverageDays) => storeDay(addDays(purchasedOn, coverageDays));

/// [medicine] after a purchase: the next one falls when this one runs out, [units] go to the stock. With [keepLater]
/// (a newer purchase is recorded already) the next one is never moved forward in time.
///
/// "Najwcześniej od" was about this purchase, so it is cleared unless it lies after [purchasedOn]: then it was typed in
/// for the next one already.
Medicine withPurchase(
  Medicine medicine, {
  required DateTime purchasedOn,
  required int coverageDays,
  required bool keepLater,
  String? quantity,
  int? units,
}) {
  final next = coveredUntil(purchasedOn, coverageDays);
  final previous = medicine.nextPurchaseOn;
  final bought = medicine.copyWith(
    nextPurchaseOn: keepLater && previous != null && previous.isAfter(next) ? previous : next,
    quantity: quantity ?? medicine.quantity,
    stock: units == null ? medicine.stock : (medicine.stock ?? 0) + units,
  );
  final earliest = medicine.earliestPurchaseOn;
  if (earliest != null && !earliest.isAfter(storeDay(purchasedOn))) bought.earliestPurchaseOn = null;
  return bought;
}

/// [medicine] without a purchase recorded by mistake: its pieces leave the stock and, when it decided about the next
/// purchase, the [others] do.
Medicine withoutPurchase(Medicine medicine, MedicinePurchase purchase, Iterable<MedicinePurchase> others) {
  DateTime until(MedicinePurchase purchase) => coveredUntil(readDay(purchase.purchasedOn), purchase.coverageDays);
  final rest = medicine.copyWith();
  if (medicine.stock case final stock?) rest.stock = math.max(0, stock - (purchase.units ?? 0));
  if (medicine.nextPurchaseOn == until(purchase)) rest.nextPurchaseOn = _latest(others.map(until));
  return rest;
}

/// [medicine] without a use recorded by mistake: the piece is back in the stock and, when this one was in use, the one
/// before it is.
Medicine withoutUsage(Medicine medicine, MedicineUsage usage, Iterable<MedicineUsage> others) {
  final rest = medicine.copyWith();
  if (medicine.stock case final stock?) rest.stock = stock + 1;
  if (medicine.inUseSince == usage.usedOn) rest.inUseSince = _latest(others.map((other) => other.usedOn));
  return rest;
}

DateTime? _latest(Iterable<DateTime> days) => days.isEmpty ? null : days.reduce((a, b) => b.isAfter(a) ? b : a);
