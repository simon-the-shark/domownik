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

  test("a monthly task on the 31st comes back on the 31st after February", () async {
    final fake = await FakeHousehold.create();
    final commands = fake.container().read(quickCommandsProvider.notifier);
    var task = await Task.db.insertRow(
      fake.session,
      Task(
        title: "Czynsz",
        dueOn: DateTime.utc(2026, 1, 31),
        repeat: TaskRepeat.monthly,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    for (final due in [DateTime.utc(2026, 2, 28), DateTime.utc(2026, 3, 31), DateTime.utc(2026, 4, 30)]) {
      await commands.apply([CompleteTask(task.id!.uuid)]);
      task = (await Task.db.findFirstRow(fake.session, where: (t) => t.doneAt.equals(null)))!;
      expect(task.dueOn, due);
    }
  });
}
