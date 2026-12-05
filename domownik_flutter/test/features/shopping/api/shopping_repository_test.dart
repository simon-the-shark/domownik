import "package:domownik/features/shopping/api/shopping_repository.dart";
import "package:domownik/providers/shopping_list_writer.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("adds, checks, clears and restores items", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(shoppingRepositoryProvider, (_, _) {});

    final added = await container.read(shoppingListWriterProvider.notifier).add([
      (name: "Mleko", quantity: 2, unit: "l", section: ShopSection.dairy),
      (name: "Chleb", quantity: null, unit: null, section: ShopSection.bakery),
    ], source: ShoppingSource.manual);
    expect(added.map((item) => item.addedBy), everyElement(fake.me.id));

    final repository = container.read(shoppingRepositoryProvider.notifier);
    await repository.setChecked([added.first], checked: true);
    final milk = await ShoppingItem.db.findById(fake.session, added.first.id!);
    expect(milk?.checkedBy, fake.me.id);
    expect(milk?.checkedAt, isNotNull);

    final removed = await repository.clearChecked();
    expect(removed.map((item) => item.name), ["Mleko"]);
    expect((await ShoppingItem.db.find(fake.session)).map((item) => item.name), ["Chleb"]);

    await repository.restore(removed);
    expect(await ShoppingItem.db.count(fake.session), 2);
  });
}
