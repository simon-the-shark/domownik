import "package:domownik/features/shopping/utils/cookidoo_merge.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _space = UuidValue.fromString("01900000-0000-7000-8000-0000000000aa");
final _now = DateTime.utc(2026, 12, 6, 12);

ShoppingItem _item(
  String name, {
  String? cookidooId,
  bool checked = false,
  ShoppingSource source = ShoppingSource.cookidoo,
}) => ShoppingItem(
  id: const Uuid().v7obj(),
  name: name,
  section: ShopSection.other,
  source: source,
  cookidooId: cookidooId,
  checkedAt: checked ? _now : null,
  createdAt: _now,
);

CookidooItem _remote(String id, String name, {bool owned = false, bool additional = false, String? description}) =>
    CookidooItem(id: id, name: name, description: description, isOwned: owned, additional: additional);

void main() {
  group("cookidooOutgoing", () {
    test("sends only check-offs made since the last sync", () {
      final out = cookidooOutgoing(
        [
          _item("ryż", cookidooId: "i1", checked: true),
          _item("cebula", cookidooId: "i2"),
          _item("mleko", cookidooId: "a1", checked: true, source: ShoppingSource.manual),
        ],
        {"i1": false, "i2": false, "a1": true},
        pushAdditional: false,
      );
      expect(out.changes.map((c) => (c.id, c.isOwned, c.additional)), [("i1", true, false)]);
      expect(out.add, isEmpty);
    });

    test("an unknown linked item is sent only when checked; manual items go out when pushing is on", () {
      final out = cookidooOutgoing(
        [
          _item("ryż", cookidooId: "i1", checked: true),
          _item("chleb", source: ShoppingSource.manual),
          _item("masło", source: ShoppingSource.manual, checked: true),
        ],
        {},
        pushAdditional: true,
      );
      expect(out.changes.map((c) => c.id), ["i1"]);
      expect(out.add, ["chleb"]);
    });
  });

  group("mergeCookidoo", () {
    test("adds new Cookidoo items with quantity and recipe, keeps items removed in the app away", () {
      final merge = mergeCookidoo(
        local: const [],
        remote: [
          CookidooItem(
            id: "i1",
            name: "ryż",
            description: "200 g",
            recipe: "Risotto",
            isOwned: false,
            additional: false,
          ),
          _remote("i2", "cebula", description: "1–2"),
          _remote("i3", "sól"),
        ],
        memory: {"i3": false},
        sent: (changes: const [], add: const [], ticks: const {}),
        space: _space,
        now: _now,
      );
      expect(merge.insert.map((i) => (i.name, i.quantity, i.unit, i.sourceLabel, i.cookidooId)), [
        ("Ryż", 200.0, "g", "Risotto", "i1"),
        ("cebula (1–2)", null, null, null, "i2"),
      ]);
      expect(merge.memory, {"i1": false, "i2": false, "i3": false});
    });

    test("a tick in Cookidoo checks the item unless the app just changed it", () {
      final rice = _item("ryż", cookidooId: "i1");
      final onion = _item("cebula", cookidooId: "i2");
      final merge = mergeCookidoo(
        local: [rice, onion],
        remote: [_remote("i1", "ryż", owned: true), _remote("i2", "cebula", owned: true)],
        memory: {"i1": false, "i2": true},
        sent: (
          changes: [CookidooChange(id: "i2", isOwned: false, additional: false)],
          add: const [],
          ticks: const {"i1": false, "i2": false},
        ),
        space: _space,
        now: _now,
      );
      expect(merge.update.single.name, "ryż");
      expect(merge.update.single.checkedAt, _now);
    });

    test("a recipe removed in Cookidoo removes its open items and unlinks the rest", () {
      final open = _item("ryż", cookidooId: "i1");
      final bought = _item("cebula", cookidooId: "i2", checked: true);
      final merge = mergeCookidoo(
        local: [open, bought],
        remote: const [],
        memory: {"i1": false, "i2": true},
        sent: (changes: const [], add: const [], ticks: const {}),
        space: _space,
        now: _now,
      );
      expect(merge.delete, [open]);
      expect(merge.update.single.cookidooId, isNull);
      expect(merge.memory, isEmpty);
    });

    test("links a pushed manual item to its new additional item", () {
      final bread = _item("Chleb", source: ShoppingSource.manual);
      final merge = mergeCookidoo(
        local: [bread],
        remote: [_remote("a9", "chleb", additional: true)],
        memory: const {},
        sent: (changes: const [], add: ["Chleb"], ticks: const {}),
        space: _space,
        now: _now,
      );
      expect(merge.insert, isEmpty);
      expect(merge.update.single.cookidooId, "a9");
    });

    test("a tick made while Cookidoo was answering stays and goes out next time", () {
      final rice = _item("ryż", cookidooId: "i1");
      final memory = {"i1": false};
      final sent = cookidooOutgoing([rice], memory, pushAdditional: false);
      final ticked = rice.copyWith(checkedAt: _now);
      final merge = _merge([ticked], [_remote("i1", "ryż")], memory: memory, sent: sent);
      expect(merge.update, isEmpty);
      expect(cookidooOutgoing([ticked], merge.memory, pushAdditional: false).changes.single.isOwned, isTrue);
    });

    test("two phones make the same row from one Cookidoo item", () {
      final remote = [_remote("i1", "ryż")];
      expect(_merge([], remote).insert.single.id, _merge([], remote).insert.single.id);
    });

    test("doubled rows from before: both phones keep the same one, ticked if either was", () {
      final a = _item("ryż", cookidooId: "i1");
      final b = _item("ryż", cookidooId: "i1", checked: true);
      final first = "${a.id}".compareTo("${b.id}") < 0 ? a : b;
      for (final local in [
        [a, b],
        [b, a],
      ]) {
        final sent = cookidooOutgoing(local, {"i1": false}, pushAdditional: false);
        expect(sent.changes.single.isOwned, isTrue);
        final merge = _merge(local, [_remote("i1", "ryż", owned: true)], memory: {"i1": false}, sent: sent);
        expect(merge.delete.map((row) => row.id), [if (first == a) b.id else a.id]);
        final kept = merge.update.where((row) => row.id == first.id).firstOrNull ?? first;
        expect(kept.checkedAt, isNotNull);
      }
    });

    test("what is new here but already bought in Cookidoo is not brought in", () {
      expect(_merge([], [_remote("i1", "ryż", owned: true)]).insert, isEmpty);
    });

    test("an item deleted in the app is ticked in Cookidoo, unless it was brought back", () {
      final out = cookidooOutgoing([], {"i1": false}, pushAdditional: false, removed: {"i1": false, "a2": true});
      expect(out.changes.map((c) => (c.id, c.isOwned, c.additional)), [("i1", true, false), ("a2", true, true)]);
      final back = _item("ryż", cookidooId: "i1");
      expect(cookidooOutgoing([back], {"i1": false}, pushAdditional: false, removed: {"i1": false}).changes, isEmpty);
    });

    test("an item put back on Cookidoo's list is to buy again", () {
      final bought = _item("ryż", checked: true).copyWith(id: cookidooRowId(_space, "i1"));
      final merge = _merge([bought], [_remote("i1", "ryż")]);
      expect(merge.insert, isEmpty);
      expect((merge.update.single.cookidooId, merge.update.single.checkedAt), ("i1", null));
    });

    test("the same product typed twice goes out once and no row is lost", () {
      final local = [_item("Mleko", source: ShoppingSource.manual), _item("mleko", source: ShoppingSource.manual)];
      final sent = cookidooOutgoing(local, {}, pushAdditional: true);
      expect(sent.add, hasLength(1));
      final merge = _merge(local, [
        _remote("a1", "mleko", owned: true, additional: true),
        _remote("a2", "mleko", additional: true),
      ], sent: sent);
      expect([...merge.insert, ...merge.delete], isEmpty);
      expect(merge.update.map((row) => row.cookidooId), ["a2", "a2"]);

      final next = _merge(merge.update, [_remote("a2", "mleko", additional: true)], memory: merge.memory);
      expect([...next.insert, ...next.update, ...next.delete], isEmpty);
    });
  });
}

CookidooMerge _merge(
  List<ShoppingItem> local,
  List<CookidooItem> remote, {
  CookidooMemory memory = const {},
  CookidooOutgoing sent = (changes: const [], add: const [], ticks: const {}),
}) => mergeCookidoo(local: local, remote: remote, memory: memory, sent: sent, space: _space, now: _now);
