import "package:domownik_client/domownik_client.dart";

import "../../../utils/fold_text.dart";
import "../../../utils/guess_section.dart";
import "../../../utils/parse_quantity_line.dart";

/// What was owned in Cookidoo after the last sync, by Cookidoo item id. Kept on the phone; it tells which side
/// changed an item since then.
typedef CookidooMemory = Map<String, bool>;

/// The request of one sync: check-offs made in the app since the last one, and manual items to add to Cookidoo's
/// additional items (only when the household turned that on).
typedef CookidooOutgoing = ({List<CookidooChange> changes, List<String> add});

/// How the local list changes after Cookidoo answered.
typedef CookidooMerge = ({
  List<ShoppingItem> insert,
  List<ShoppingItem> update,
  List<ShoppingItem> delete,
  CookidooMemory memory,
});

/// Check-offs on linked items since the last sync, and manual items not yet in Cookidoo.
CookidooOutgoing cookidooOutgoing(List<ShoppingItem> local, CookidooMemory memory, {required bool pushAdditional}) {
  final changes = <CookidooChange>[];
  for (final item in local) {
    final id = item.cookidooId;
    if (id == null) continue;
    final owned = item.checkedAt != null;
    final before = memory[id];
    if (before == null ? owned : before != owned) {
      changes.add(CookidooChange(id: id, isOwned: owned, additional: item.source != ShoppingSource.cookidoo));
    }
  }
  final add = pushAdditional
      ? [
          for (final item in local)
            if (item.source == ShoppingSource.manual && item.cookidooId == null && item.checkedAt == null) item.name,
        ]
      : <String>[];
  return (changes: changes, add: add);
}

/// Merges Cookidoo's list ([remote], already with [sent] applied) into the local one. Cookidoo's own changes (a
/// recipe added or removed there, an item ticked in Thermomix) win unless the app changed the same item in this
/// sync. Items removed in the app stay removed.
CookidooMerge mergeCookidoo({
  required List<ShoppingItem> local,
  required List<CookidooItem> remote,
  required CookidooMemory memory,
  required CookidooOutgoing sent,
  required DateTime now,
  UuidValue? me,
}) {
  final byId = <String, ShoppingItem>{for (final item in local) ?item.cookidooId: item};
  final sentIds = {for (final change in sent.changes) change.id};
  final pushed = <String, ShoppingItem>{
    for (final item in local)
      if (item.source == ShoppingSource.manual && item.cookidooId == null && sent.add.contains(item.name))
        foldText(item.name): item,
  };
  final insert = <ShoppingItem>[];
  final update = <ShoppingItem>[];
  final delete = <ShoppingItem>[];
  final seen = <String>{};

  for (final item in remote) {
    seen.add(item.id);
    var current = byId[item.id];
    if (current == null && item.additional) {
      current = pushed.remove(foldText(item.name));
      if (current != null) {
        current = current.copyWith(cookidooId: item.id);
        update.add(current);
        continue;
      }
    }
    if (current == null) {
      if (memory.containsKey(item.id)) continue; // removed in the app
      insert.add(_newItem(item, now: now, me: me));
      continue;
    }
    final owned = current.checkedAt != null;
    if (owned != item.isOwned && !sentIds.contains(item.id)) {
      update.add(
        item.isOwned
            ? current.copyWith(checkedAt: now, checkedBy: me)
            : (current.copyWith()
                ..checkedAt = null
                ..checkedBy = null),
      );
    }
  }

  for (final MapEntry(key: id, value: item) in byId.entries) {
    if (seen.contains(id)) continue;
    if (item.source == ShoppingSource.cookidoo && item.checkedAt == null) {
      delete.add(item);
    } else {
      update.add(item.copyWith()..cookidooId = null);
    }
  }

  return (insert: insert, update: update, delete: delete, memory: {for (final item in remote) item.id: item.isOwned});
}

ShoppingItem _newItem(CookidooItem item, {required DateTime now, UuidValue? me}) {
  final description = item.description;
  final parsed = description == null ? null : parseQuantityLine("$description ${item.name}");
  final clean = parsed != null && foldText(parsed.name) == foldText(item.name);
  return ShoppingItem(
    name: clean ? parsed.name : (description == null ? item.name : "${item.name} ($description)"),
    quantity: clean ? parsed.quantity : null,
    unit: clean ? parsed.unit : null,
    section: guessSection(item.name),
    source: item.additional ? ShoppingSource.manual : ShoppingSource.cookidoo,
    sourceLabel: item.recipe,
    addedBy: me,
    checkedAt: item.isOwned ? now : null,
    checkedBy: item.isOwned ? me : null,
    cookidooId: item.id,
    createdAt: now,
  );
}
