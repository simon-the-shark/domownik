import "dart:math" as math;

import "../../../config/medicine_config.dart";
import "../../../utils/dates.dart";
import "../models/imported_supply.dart";
import "diabetyk24_proposals.dart";
import "supply_guess.dart";

/// A supply the cabinet doesn't have yet, worked out from the order lines of one product. `key` identifies it in
/// the list; `type` is null when the product doesn't look like a diabetes supply (glucose tablets, a pump case);
/// `lines` are newest first.
typedef SupplyDraft = ({String key, SupplyType? type, SupplySetup setup, List<Diabetyk24Proposal> lines});

/// Supplies to add from the proposals that match no supply, one per product (same short name), diabetes supplies
/// first. Each one gets the wear time of its kind, the pieces still left (bought minus worn since the oldest order)
/// and the next purchase (newest order plus what it covers).
List<SupplyDraft> diabetyk24SupplyDrafts(List<Diabetyk24Proposal> proposals) {
  final groups = <String, List<Diabetyk24Proposal>>{};
  for (final proposal in proposals) {
    if (proposal.medicine != null) continue;
    groups.putIfAbsent(supplyName(proposal.item.name).toLowerCase(), () => []).add(proposal);
  }
  final drafts = [for (final MapEntry(:key, value: lines) in groups.entries) _draft(key, lines)];
  return [...drafts.where((draft) => draft.type != null), ...drafts.where((draft) => draft.type == null)];
}

SupplyDraft _draft(String key, List<Diabetyk24Proposal> lines) {
  final newest = lines.first;
  final guess = guessSupply(newest.item.name);
  final wear = guess?.wearDays;
  final purchases = [for (final line in lines) importedPurchase(line, wearDays: wear)];
  final counted = [for (final line in lines) ?line.item.units];
  int? stock;
  if (counted.isNotEmpty) {
    final bought = counted.fold(0, (sum, units) => sum + units);
    final oldest = lines.map((line) => line.order.placedOn).reduce((a, b) => a.isBefore(b) ? a : b);
    final worn = wear == null ? 0 : math.max(0, -daysFromToday(oldest)) ~/ wear;
    stock = math.max(0, bought - worn);
  }
  return (
    key: key,
    type: guess?.type,
    setup: (
      name: supplyName(newest.item.name),
      wearDays: wear,
      stock: stock,
      nextPurchaseOn: addDays(newest.order.placedOn, purchases.first.coverageDays),
      purchases: purchases,
    ),
    lines: lines,
  );
}

/// The purchase an order line becomes. It covers the pieces times the wear time when both are known, else what the
/// proposal carries (the supply's last purchase), else a month.
ImportedPurchase importedPurchase(Diabetyk24Proposal proposal, {int? wearDays}) {
  final units = proposal.item.units;
  final byWear = wearDays != null && units != null && wearDays > 0 && units > 0 ? wearDays * units : null;
  return (
    externalRef: proposal.ref,
    purchasedOn: proposal.order.placedOn,
    units: units,
    coverageDays: byWear ?? proposal.coverageDays ?? MedicineConfig.daysPerMonth,
  );
}
