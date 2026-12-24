import "package:domownik/features/shopping/api/shopping_repository.dart";
import "package:domownik/features/shopping/api/stores_repository.dart";
import "package:domownik/features/shopping/shopping.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _at = DateTime.utc(2026, 12, 5);

class _FakeShopping extends ShoppingRepository {
  _FakeShopping(this.items);

  final List<ShoppingItem> items;
  final checked = <String>[];

  @override
  Stream<IList<ShoppingItem>> build() => Stream.value(items.toIList());

  @override
  Future<void> setChecked(Iterable<ShoppingItem> items, {required bool checked}) async =>
      this.checked.addAll(items.map((item) => item.name));
}

class _NoStores extends StoresRepository {
  @override
  Stream<IList<Store>> build() => Stream.value(const IListConst([]));
}

ShoppingItem _item(
  String name,
  ShopSection section, {
  ShoppingSource source = ShoppingSource.manual,
  bool checked = false,
}) => ShoppingItem(
  id: UuidValue.fromString(
    "01900000-0000-7000-8000-${name.hashCode.toRadixString(16).padLeft(12, "0").substring(0, 12)}",
  ),
  name: name,
  section: section,
  source: source,
  sourceLabel: source == ShoppingSource.manual ? null : "Żurek z jajkiem",
  checkedAt: checked ? _at : null,
  createdAt: _at,
);

void main() {
  testWidgets("shows sections, the summary and checks an item", (tester) async {
    usePhoneSize(tester);
    final fake = _FakeShopping([
      _item("Mleko", ShopSection.dairy),
      _item("Jajka", ShopSection.dairy, source: ShoppingSource.recipe),
      _item("Pietruszka", ShopSection.vegetables),
      _item("Jabłka", ShopSection.vegetables, checked: true),
    ]);
    await pumpApp(
      tester,
      ShoppingScreen(onAddReceipt: (_) {}, onCamera: () {}),
      overrides: [
        ...widgetTestOverrides(),
        shoppingRepositoryProvider.overrideWith(() => fake),
        storesRepositoryProvider.overrideWith(_NoStores.new),
      ],
    );
    await tester.pump();

    spotText(t.shopping.summary(toBuy: 3, checked: 1)).existsOnce();
    spotText(t.shopping.sections.dairy.toUpperCase()).existsOnce();
    spotText(t.shopping.checkedSection.toUpperCase()).existsOnce();
    spotText(t.shopping.sources.recipe).existsOnce();

    await tester.tap(find.bySemanticsLabel("Mleko").last);
    await tester.pumpAndSettle();
    expect(fake.checked, ["Mleko"]);
  });

  testWidgets("shows the empty state", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      ShoppingScreen(onAddReceipt: (_) {}, onCamera: () {}),
      overrides: [
        ...widgetTestOverrides(),
        shoppingRepositoryProvider.overrideWith(() => _FakeShopping(const [])),
        storesRepositoryProvider.overrideWith(_NoStores.new),
      ],
    );
    await tester.pump();

    spotText(t.shopping.empty).existsOnce();
  });

  testWidgets("large text on a small phone: whole names and labels", (tester) async {
    await pumpApp(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: 2,
        child: ShoppingScreen(onAddReceipt: (_) {}, onCamera: () {}),
      ),
      window: const Size(320, 844),
      overrides: [
        ...widgetTestOverrides(),
        shoppingRepositoryProvider.overrideWith(
          () => _FakeShopping([_item("Cebula", ShopSection.vegetables, source: ShoppingSource.recipe)]),
        ),
        storesRepositoryProvider.overrideWith(_NoStores.new),
      ],
    );
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump();
    // The badge went below the name instead of squeezing it.
    final name = tester.getRect(find.text("Cebula"));
    expect(tester.getTopLeft(find.text(t.shopping.sources.recipe)).dy, greaterThanOrEqualTo(name.bottom));
  });
}
