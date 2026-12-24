import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../config/diabetyk24_config.dart";
import "../../../utils/dates.dart";
import "../models/diabetyk24_order.dart";
import "supply_guess.dart";

/// An order line not recorded yet, offered as a purchase. `medicine` is the supply it most likely is (null when
/// nothing matches: a new supply); `coverageDays` is the pieces times that supply's wear time, else its last
/// purchase's coverage.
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
    if (isCancelled(order)) continue;
    for (final item in _bySlug(order.items)) {
      final ref = diabetyk24Ref(order.number, item.slug);
      if (recorded.contains(ref) || dismissed.contains(ref)) continue;
      final medicine = _supplyFor(item, purchases, supplies);
      final last = medicine == null ? null : purchases.where((p) => p.medicineId == medicine.id).firstOrNull;
      final wear = medicine?.wearDays;
      final units = item.units;
      final coverage = wear != null && units != null && wear > 0 && units > 0 ? wear * units : last?.coverageDays;
      proposals.add((ref: ref, order: order, item: item, medicine: medicine, coverageDays: coverage));
    }
  }
  return proposals..sort((a, b) => b.order.placedOn.compareTo(a.order.placedOn));
}

/// One line per product: an order with the same product twice (refunded and paid) counts its pieces together, for both
/// lines have the same ref.
Iterable<Diabetyk24Item> _bySlug(List<Diabetyk24Item> items) {
  final lines = <String, Diabetyk24Item>{};
  for (final item in items) {
    lines.update(
      item.slug,
      (line) => (
        name: line.name,
        slug: line.slug,
        units: line.units == null && item.units == null ? null : (line.units ?? 0) + (item.units ?? 0),
      ),
      ifAbsent: () => item,
    );
  }
  return lines.values;
}

bool isCancelled(Diabetyk24Order order) => order.status.toLowerCase().contains(_cancelled);

/// The supply a purchase of this product was recorded for before.
Medicine? recordedSupply(Diabetyk24Item item, Iterable<MedicinePurchase> purchases, List<Medicine> supplies) {
  final byId = {for (final supply in supplies) supply.id: supply};
  final suffix = ":${item.slug}";
  for (final purchase in purchases) {
    if (purchase.externalRef?.endsWith(suffix) ?? false) {
      if (byId[purchase.medicineId] case final known?) return known;
    }
  }
  return null;
}

/// The supply this product was recorded for before, else the one with this product's own name; otherwise the one whose
/// name shares the most words with it, counting a supply of the same kind (a sensor for a sensor) as one more shared
/// word. A supply of another kind never matches, so "Pojemnik … MiniMed" doesn't land on "Sensor … MiniMed".
Medicine? _supplyFor(Diabetyk24Item item, IList<MedicinePurchase> purchases, List<Medicine> supplies) {
  if (recordedSupply(item, purchases, supplies) case final known?) return known;
  final name = supplyName(item.name).toLowerCase();
  if (supplies.where((supply) => supply.name.trim().toLowerCase() == name).firstOrNull case final same?) return same;
  final words = _stems(item.name);
  final type = guessSupply(item.name)?.type;
  Medicine? best;
  var bestScore = 0;
  for (final supply in supplies) {
    final supplyType = guessSupply(supply.name)?.type;
    if (type != null && supplyType != null && type != supplyType) continue;
    final sameType = type != null && type == supplyType;
    final score = _stems(supply.name).intersection(words).length * 2 + (sameType ? 1 : 0);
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
