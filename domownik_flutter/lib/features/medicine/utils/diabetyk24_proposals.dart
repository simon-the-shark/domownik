import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../config/diabetyk24_config.dart";
import "../../../utils/dates.dart";
import "../models/diabetyk24_order.dart";

/// An order line not recorded yet, offered as a purchase. `medicine` is the supply it most likely is (null when
/// nothing matches); `coverageDays` repeats that supply's last purchase.
typedef Diabetyk24Proposal = ({
  String ref,
  Diabetyk24Order order,
  Diabetyk24Item item,
  Medicine? medicine,
  int? coverageDays,
});

/// `MedicinePurchase.externalRef` of an imported order line.
String diabetyk24Ref(String orderNumber, String slug) => "${Diabetyk24Config.refPrefix}:$orderNumber:$slug";

/// Order lines from the last [Diabetyk24Config.proposalWindowDays] days that are neither recorded (a purchase
/// with their ref) nor skipped, newest first. Cancelled orders are left out.
List<Diabetyk24Proposal> diabetyk24Proposals({
  required List<Diabetyk24Order> orders,
  required IList<MedicinePurchase> purchases,
  required List<Medicine> supplies,
  required ISet<String> dismissed,
}) {
  final recorded = {for (final purchase in purchases) ?purchase.externalRef};
  final proposals = <Diabetyk24Proposal>[];
  for (final order in orders) {
    if (daysFromToday(order.placedOn) < -Diabetyk24Config.proposalWindowDays) continue;
    if (order.status.toLowerCase().contains(_cancelled)) continue;
    for (final item in order.items) {
      final ref = diabetyk24Ref(order.number, item.slug);
      if (recorded.contains(ref) || dismissed.contains(ref)) continue;
      final medicine = _supplyFor(item, purchases, supplies);
      final last = medicine == null ? null : purchases.where((p) => p.medicineId == medicine.id).firstOrNull;
      proposals.add((ref: ref, order: order, item: item, medicine: medicine, coverageDays: last?.coverageDays));
    }
  }
  return proposals..sort((a, b) => b.order.placedOn.compareTo(a.order.placedOn));
}

/// The supply this product was recorded as before; otherwise the one whose name shares the most words with it.
Medicine? _supplyFor(Diabetyk24Item item, IList<MedicinePurchase> purchases, List<Medicine> supplies) {
  final byId = {for (final supply in supplies) supply.id: supply};
  final suffix = ":${item.slug}";
  for (final purchase in purchases) {
    if (purchase.externalRef?.endsWith(suffix) ?? false) {
      if (byId[purchase.medicineId] case final known?) return known;
    }
  }
  final words = _stems(item.name);
  Medicine? best;
  var bestScore = 0;
  for (final supply in supplies) {
    final score = _stems(supply.name).intersection(words).length;
    if (score > bestScore) (best, bestScore) = (supply, score);
  }
  return best;
}

/// Word stems: lower case, letters only, the first [_stemLength] letters, so "Sensory" meets "Sensor".
Set<String> _stems(String text) => {
  for (final word in text.toLowerCase().split(RegExp(r"[^\p{L}]+", unicode: true)))
    if (word.length > _stemLength) word.substring(0, _stemLength) else if (word.length >= _minWord) word,
};

const _minWord = 4;
const _stemLength = 6;

/// The shop's "Anulowane" status.
const _cancelled = "anul";
