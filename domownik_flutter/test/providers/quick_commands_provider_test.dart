import "package:domownik/providers/quick_commands_provider.dart";
import "package:domownik/utils/quick_command.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/fake_household.dart";

void main() {
  test("widget and assistant commands add to and tick off the shopping list", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final session = fake.session;
    final bread = await ShoppingItem.db.insertRow(
      session,
      ShoppingItem(
        name: "Chleb",
        section: ShopSection.bakery,
        source: ShoppingSource.manual,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final applied = await container
        .read(quickCommandsProvider.notifier)
        .apply(parseQuickCommands('mleko i 2 l soku\n{"op":"shopping.check","id":"${bread.id!.uuid}"}'));

    expect(applied, 3);
    final rows = await ShoppingItem.db.find(session, orderBy: (t) => t.createdAt);
    final open = {
      for (final row in rows)
        if (row.checkedAt == null) row.name: row,
    };
    expect(open.keys, unorderedEquals(["Mleko", "Soku"]));
    expect(open["Soku"]?.quantity, 2);
    expect(rows.firstWhere((row) => row.id == bread.id).checkedBy, fake.me.id);
  });
}
