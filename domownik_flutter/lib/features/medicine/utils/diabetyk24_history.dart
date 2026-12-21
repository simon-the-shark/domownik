import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../config/diabetyk24_config.dart";
import "../../../utils/dates.dart";
import "../models/diabetyk24_order.dart";
import "diabetyk24_proposals.dart";
import "supply_guess.dart";

/// A diabetes supply known only from the orders. `key` is the same for every order of the product, however the shop
/// words its name.
typedef OrderedSupply = ({String key, String name, int? wearDays});

/// Diabetes supplies from the last [Diabetyk24Config.historyDays] days of [orders] that the cabinet does not have:
/// one per product, named after its newest order. Cancelled orders and products that are not diabetes supplies are left
/// out, and so are the [added] ones (their keys): those were added before, so the person removed them.
List<OrderedSupply> missingSupplies({
  required List<Diabetyk24Order> orders,
  required List<Medicine> supplies,
  required Iterable<MedicinePurchase> purchases,
  required ISet<String> added,
}) {
  final recent = orders.where(isRecentOrder).where((order) => !isCancelled(order)).toList()
    ..sort((a, b) => b.placedOn.compareTo(a.placedOn));
  final missing = <String, OrderedSupply>{};
  for (final item in recent.expand((order) => order.items)) {
    final guess = guessSupply(item.name);
    if (guess == null) continue;
    final name = supplyName(item.name);
    final key = [guess.type.name, ..._distinctive(name).toList()..sort()].join(" ");
    if (added.contains(key) || missing.containsKey(key)) continue;
    if (recordedSupply(item, purchases, supplies) != null) continue;
    if (supplies.any((supply) => _covers(supply, guess.type, name))) continue;
    missing[key] = (key: key, name: name, wearDays: guess.wearDays);
  }
  return missing.values.toList();
}

/// Placed within the last [Diabetyk24Config.historyDays] days.
bool isRecentOrder(Diabetyk24Order order) => daysFromToday(order.placedOn) >= -Diabetyk24Config.historyDays;

/// The [read] orders over the [cached] ones (a status may have changed), newest first, without those older than the
/// history the app keeps.
List<Diabetyk24Order> mergeOrders(List<Diabetyk24Order> cached, List<Diabetyk24Order> read) {
  final byNumber = {
    for (final order in [...cached, ...read]) order.number: order,
  };
  return byNumber.values.where(isRecentOrder).toList()..sort((a, b) => b.placedOn.compareTo(a.placedOn));
}

/// Whether [supply] in the cabinet is a product called [name] of this [type]: the same product, a general entry
/// ("Sensory"), or one that shares a word that tells products apart ("Sensory Simplera", "Libre").
bool _covers(Medicine supply, SupplyType type, String name) {
  if (supply.name.trim().toLowerCase() == name.toLowerCase()) return true;
  final supplyType = guessSupply(supply.name)?.type;
  if (supplyType != null && supplyType != type) return false;
  Set<String> words(String text) => _distinctive(text).where((word) => word.contains(_letters)).toSet();
  final own = words(supply.name);
  return own.isEmpty ? supplyType == type : own.intersection(words(name)).isNotEmpty;
}

/// Words and numbers that tell products of one kind apart: "Zestaw infuzyjny MiniMed Quick-set 6 mm" → quick, 6, mm.
Set<String> _distinctive(String name) => {
  for (final word in name.toLowerCase().split(RegExp(r"[^\p{L}\p{N}]+", unicode: true)))
    if (word.isNotEmpty && !_general.hasMatch(word)) word,
};

final _letters = RegExp(r"\p{L}{3}", unicode: true);

/// Words any product of the kind can have, by their beginning or whole; the pump's brand is one of them.
final _general = RegExp(
  "^(?:sensor|czujnik|system|monitor|glikemi|glukoz|glukom|pojemnik|zbiornik|reservoir|insulin|zestaw|infuz|infus|"
  "wkłu|kaniul|pasek|paski|strip|test|lancet|igł|igl|needle|plast|patch|transmi|nadajnik|minimed|medtronic|pomp|pump|"
  r"refund|(?:cgm|nfz|set|sety|pen|pena|penów|szt|op|na|do|dla|z|ze|i|w|the|for|of)$)",
);
