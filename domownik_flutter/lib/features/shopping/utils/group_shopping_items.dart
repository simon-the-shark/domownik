import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/product_key.dart";
import "../models/shopping_group.dart";

/// Units that add up, as (what they measure, how many of the smallest one).
const _metric = {
  "g": (_mass, 1),
  "dag": (_mass, 10),
  "dkg": (_mass, 10),
  "kg": (_mass, _perBig),
  "ml": (_volume, 1),
  "l": (_volume, _perBig),
};
const _mass = "g";
const _volume = "ml";
const _big = {_mass: "kg", _volume: "l"};
const _perBig = 1000;

const _piece = "";
const _pieces = {"", "szt", "sztuka", "sztuki", "sztuk"};
const _packs = {"op", "opak", "opakowanie", "opakowania", "opakowań"};

/// Merges rows of the same product, splits them into "to buy" by section (in the store's [order]) and "checked".
/// "2 szt. cebuli" joins "1 cebula" and "500 g mąki" joins "1 kg mąki"; amounts that can't be added stay apart.
ShoppingListView groupShoppingItems(Iterable<ShoppingItem> items, List<ShopSection> order) {
  final groups = <(bool, String, String), List<ShoppingItem>>{};
  for (final item in items) {
    (groups[(item.checkedAt != null, productNameKey(item.name), _measure(item.unit))] ??= []).add(item);
  }
  final all = [for (final rows in groups.values) _group(rows)];
  return ShoppingListView(
    sections: [
      for (final section in order)
        if (all.where((group) => !group.checked && group.section == section).toList() case final groups
            when groups.isNotEmpty)
          (section, groups.toIList()),
    ].toIList(),
    checked: all.where((group) => group.checked).toIList(),
  );
}

ShoppingGroup _group(List<ShoppingItem> rows) {
  final units = {for (final row in rows) _unitName(row.unit)};
  final sameUnit = units.length == 1 || _metric[units.first] == null;
  double? quantity;
  for (final row in rows) {
    final amount = row.quantity;
    if (amount == null) continue;
    quantity = (quantity ?? 0) + (sameUnit ? amount : amount * _metric[_unitName(row.unit)]!.$2);
  }
  var unit = rows.map((row) => row.unit).nonNulls.firstOrNull;
  if (!sameUnit) {
    final small = _metric[units.first]!.$1;
    final big = quantity != null && quantity >= _perBig;
    unit = big ? _big[small] : small;
    if (big) quantity = quantity / _perBig;
  }
  return ShoppingGroup(
    name: rows.first.name.trim(),
    section: rows.first.section,
    items: rows.toIList(),
    unit: unit,
    quantity: quantity,
  );
}

/// What [unit] measures: rows with the same one can be added up.
String _measure(String? unit) {
  final name = _unitName(unit);
  if (_metric[name] case (final measure, _)?) return measure;
  if (_pieces.contains(name)) return _piece;
  return _packs.contains(name) ? _packs.first : stemWord(name);
}

String _unitName(String? unit) => (unit ?? "").trim().toLowerCase().replaceFirst(RegExp(r"\.$"), "");
