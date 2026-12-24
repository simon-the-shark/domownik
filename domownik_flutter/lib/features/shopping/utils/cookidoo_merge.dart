import "package:domownik_client/domownik_client.dart";

import "../../../config/cookidoo_config.dart";
import "../../../utils/fold_text.dart";
import "../../../utils/guess_section.dart";
import "../../../utils/parse_quantity_line.dart";

/// What was owned in Cookidoo after the last sync, by Cookidoo item id. Kept on the phone; it tells which side
/// changed an item since then.
typedef CookidooMemory = Map<String, bool>;

/// Linked items deleted in the app, by Cookidoo item id: whether each is one of Cookidoo's additional items.
typedef CookidooRemoved = Map<String, bool>;

/// The request of one sync: check-offs made in the app since the last one, and manual items to add to Cookidoo's
/// additional items (only when the household turned that on). `ticks` remembers what was ticked in the app when it was
/// sent, by Cookidoo item id: the call takes seconds, and a tick made meanwhile must survive the answer.
typedef CookidooOutgoing = ({List<CookidooChange> changes, List<String> add, Map<String, bool> ticks});

/// How the local list changes after Cookidoo answered.
typedef CookidooMerge = ({
  List<ShoppingItem> insert,
  List<ShoppingItem> update,
  List<ShoppingItem> delete,
  CookidooMemory memory,
});

/// Check-offs on linked items since the last sync, and manual items not yet in Cookidoo. An item [removed] in the app
/// is ticked in Cookidoo, or the other phone would bring it back.
CookidooOutgoing cookidooOutgoing(
  List<ShoppingItem> local,
  CookidooMemory memory, {
  required bool pushAdditional,
  CookidooRemoved removed = const {},
}) {
  final linked = _linked(local);
  final ticks = {for (final MapEntry(:key, value: rows) in linked.entries) key: _isOwned(rows)};
  final changes = [
    for (final MapEntry(key: id, value: owned) in ticks.entries)
      if (owned != (memory[id] ?? false))
        CookidooChange(id: id, isOwned: owned, additional: linked[id]!.first.source != ShoppingSource.cookidoo),
    for (final MapEntry(key: id, value: additional) in removed.entries)
      if (!linked.containsKey(id) && memory[id] != true) CookidooChange(id: id, isOwned: true, additional: additional),
  ];
  final add = <String, String>{
    if (pushAdditional)
      for (final item in local)
        if (_isUnsent(item) && item.checkedAt == null) foldText(item.name): item.name,
  };
  return (changes: changes, add: add.values.toList(), ticks: ticks);
}

/// Merges Cookidoo's list ([remote], already with [sent] applied) into the local one. Cookidoo's own changes (a
/// recipe added or removed there, an item ticked in Thermomix) win unless the app changed the same item in this
/// sync. Items removed in the app stay removed, and what is new here but already bought is not brought in.
///
/// New rows get an id made from [space] and the Cookidoo id, so two phones syncing at once add the same row.
CookidooMerge mergeCookidoo({
  required List<ShoppingItem> local,
  required List<CookidooItem> remote,
  required CookidooMemory memory,
  required CookidooOutgoing sent,
  required UuidValue space,
  required DateTime now,
  UuidValue? me,
}) {
  final linked = _linked(local);
  final byRowId = {for (final item in local) item.id: item};
  final sentIds = {for (final change in sent.changes) change.id};
  final sentNames = sent.add.map(foldText).toSet();
  final pushed = <String, List<ShoppingItem>>{};
  for (final item in local) {
    final name = foldText(item.name);
    if (_isUnsent(item) && sentNames.contains(name)) (pushed[name] ??= []).add(item);
  }
  final insert = <ShoppingItem>[];
  final update = <ShoppingItem>[];
  final delete = <ShoppingItem>[];
  final seen = <String>{};

  ShoppingItem ticked(ShoppingItem row, {required bool owned}) =>
      row.copyWith(checkedAt: owned ? now : null, checkedBy: owned ? me : null);

  for (final item in remote) {
    seen.add(item.id);
    if (item.additional && !item.isOwned) {
      for (final row in pushed.remove(foldText(item.name)) ?? const <ShoppingItem>[]) {
        update.add(row.copyWith(cookidooId: item.id));
        // Linked in this round: already as Cookidoo has it.
        linked.putIfAbsent(item.id, () => []);
      }
    }
    final rows = linked[item.id];
    if (rows == null) {
      if (item.isOwned || memory.containsKey(item.id)) continue; // bought already, or removed in the app
      final id = cookidooRowId(space, item.id);
      final before = byRowId[id];
      if (before == null) {
        insert.add(_newItem(item, id: id, now: now, me: me));
      } else {
        // Was taken off Cookidoo's list and put back.
        update.add(ticked(before, owned: false).copyWith(cookidooId: item.id));
      }
      continue;
    }
    if (rows.isEmpty) continue;
    // Two phones used to add the same item twice, each under its own id. Both keep the one with the lowest id.
    final [first, ...rest] = rows;
    final doubled = first.source == ShoppingSource.cookidoo ? rest : const <ShoppingItem>[];
    delete.addAll(doubled);
    final kept = [first, if (doubled.isEmpty) ...rest];

    final changedMeanwhile = _isOwned(rows) != (sent.ticks[item.id] ?? false);
    final owned = sentIds.contains(item.id) || changedMeanwhile ? _isOwned(rows) : item.isOwned;
    if (doubled.isEmpty && _isOwned(rows) == owned) continue;
    update.addAll([
      for (final row in kept)
        if ((row.checkedAt != null) != owned) ticked(row, owned: owned),
    ]);
  }

  for (final MapEntry(key: id, value: rows) in linked.entries) {
    if (seen.contains(id)) continue;
    for (final item in rows) {
      if (item.source == ShoppingSource.cookidoo && item.checkedAt == null) {
        delete.add(item);
      } else {
        update.add(item.copyWith()..cookidooId = null);
      }
    }
  }

  return (insert: insert, update: update, delete: delete, memory: {for (final item in remote) item.id: item.isOwned});
}

/// The id of the row made from a Cookidoo item: the same on every phone.
UuidValue cookidooRowId(UuidValue space, String cookidooId) =>
    const Uuid().v5obj(CookidooConfig.idNamespace, "$space/$cookidooId");

/// Rows by the Cookidoo item they are linked to, each list in the order of ids.
Map<String, List<ShoppingItem>> _linked(List<ShoppingItem> local) {
  final linked = <String, List<ShoppingItem>>{};
  for (final item in [...local]..sort((a, b) => "${a.id}".compareTo("${b.id}"))) {
    if (item.cookidooId case final id?) (linked[id] ??= []).add(item);
  }
  return linked;
}

/// Bought once any copy of a doubled Cookidoo row is, but only once every hand-added row of the same name is.
bool _isOwned(List<ShoppingItem> rows) => rows.first.source == ShoppingSource.cookidoo
    ? rows.any((row) => row.checkedAt != null)
    : rows.every((row) => row.checkedAt != null);

/// Added by hand and not in Cookidoo yet.
bool _isUnsent(ShoppingItem item) => item.source == ShoppingSource.manual && item.cookidooId == null;

ShoppingItem _newItem(CookidooItem item, {required UuidValue id, required DateTime now, UuidValue? me}) {
  final description = item.description;
  final parsed = description == null ? null : parseQuantityLine("$description ${item.name}");
  final clean = parsed != null && foldText(parsed.name) == foldText(item.name);
  return ShoppingItem(
    id: id,
    name: clean ? parsed.name : (description == null ? item.name : "${item.name} ($description)"),
    quantity: clean ? parsed.quantity : null,
    unit: clean ? parsed.unit : null,
    section: guessSection(item.name),
    source: item.additional ? ShoppingSource.manual : ShoppingSource.cookidoo,
    sourceLabel: item.recipe,
    addedBy: me,
    cookidooId: item.id,
    createdAt: now,
  );
}
