import "package:domownik_server/src/cookidoo/cookidoo_update.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:test/test.dart";

CookidooItem _item(String id, String name, {bool owned = false, bool additional = false}) =>
    CookidooItem(id: id, name: name, isOwned: owned, additional: additional);

void main() {
  test("a product waiting in Cookidoo isn't added twice; one bought before is", () {
    final update = cookidooUpdate(
      [_item("a1", "Mleko", additional: true), _item("a2", "chleb", additional: true, owned: true), _item("i1", "sól")],
      const [],
      ["mleko ", "Chleb", "Sól", "sól"],
    );
    expect(update.add, ["Chleb", "Sól"]);
  });

  test("only check-offs that change something on the list go out", () {
    final update = cookidooUpdate(
      [_item("a1", "Mleko", additional: true), _item("i1", "sól", owned: true)],
      [
        CookidooChange(id: "a1", isOwned: true, additional: false),
        CookidooChange(id: "i1", isOwned: true, additional: false),
        CookidooChange(id: "gone", isOwned: true, additional: false),
      ],
      const [],
    );
    expect(update.changes.map((change) => (change.id, change.additional)), [("a1", true)]);
  });
}
