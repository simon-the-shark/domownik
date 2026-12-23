import "package:domownik/features/shopping/api/stores_repository.dart";
import "package:domownik/features/shopping/utils/section_order.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("a deleted store comes back with the order of its sections as it was last", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    container.listen(storesRepositoryProvider, (_, _) {});
    final repository = container.read(storesRepositoryProvider.notifier);
    final store = await repository.create("Biedronka");
    final order = ShopSection.values.reversed.toList();
    await repository.saveOrder(store, order);

    final deleted = await repository.delete(store);
    expect(await Store.db.count(fake.session), 0);
    await repository.restore(deleted);
    final restored = (await Store.db.find(fake.session)).single;
    expect((restored.id, restored.name), (store.id, "Biedronka"));
    expect(decodeSectionOrder(restored.sectionOrder), order);
  });
}
