import "package:domownik/utils/store_changes.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart";

import "../testing/local_session.dart";
import "../testing/sync_phones.dart";

final _user = UuidValue.fromString("01900000-0000-7000-8000-000000000001");

Future<({OfflineSyncDatabaseSession mine, OfflineSyncDatabaseSession hers})> _twoPhones() async =>
    (mine: await createLocalSession(_user), hers: await createLocalSession(_user));

void main() {
  test("changes two people made to different fields offline both survive the sync", () async {
    final (:mine, :hers) = await _twoPhones();
    final onMine = await ShoppingItem.db.insertRow(
      mine,
      ShoppingItem(
        name: "Mleko",
        quantity: 1,
        section: ShopSection.dairy,
        source: ShoppingSource.manual,
        createdAt: DateTime.utc(2026),
      ),
    );
    await syncPhones(mine, hers);
    final onHers = (await ShoppingItem.db.find(hers)).single;

    await mine.db.transaction((tx) => onMine.copyWith(quantity: 3).storeChanges(mine, since: onMine, transaction: tx));
    final checkedAt = DateTime.utc(2026, 1, 2);
    await hers.db.transaction(
      (tx) => onHers.copyWith(checkedAt: checkedAt).storeChanges(hers, since: onHers, transaction: tx),
    );
    await syncPhones(mine, hers);

    for (final phone in [mine, hers]) {
      final item = (await ShoppingItem.db.find(phone)).single;
      expect((item.quantity, item.checkedAt), (3, checkedAt));
    }
  });

  test("columns stored together come from one person after a sync", () async {
    final (:mine, :hers) = await _twoPhones();
    final onMine = await Expense.db.insertRow(
      mine,
      Expense(
        title: "Zakupy",
        amount: 100,
        currency: "PLN",
        category: ExpenseCategory.groceries,
        spentOn: DateTime.utc(2026),
        split: SplitKind.household,
        shareA: 60,
        shareB: 40,
        createdAt: DateTime.utc(2026),
      ),
    );
    await syncPhones(mine, hers);
    final onHers = (await Expense.db.find(hers)).single;

    const together = {"amount", "shareA", "shareB"};
    await mine.db.transaction(
      (tx) => onMine
          .copyWith(amount: 200, shareA: 120, shareB: 80)
          .storeChanges(mine, since: onMine, transaction: tx, together: together),
    );
    await hers.db.transaction(
      (tx) => onHers
          .copyWith(shareA: 50, shareB: 50)
          .storeChanges(hers, since: onHers, transaction: tx, together: together),
    );
    await syncPhones(mine, hers);

    for (final phone in [mine, hers]) {
      final expense = (await Expense.db.find(phone)).single;
      expect(expense.shareA + expense.shareB, expense.amount);
    }
  });

  test("clears a field and leaves an unchanged row alone", () async {
    final phone = await createLocalSession(_user);
    final note = await Note.db.insertRow(
      phone,
      Note(title: "Kody", body: "1234", updatedAt: DateTime.utc(2026), createdAt: DateTime.utc(2026)),
    );
    final cleared = await phone.db.transaction(
      (tx) => (note.copyWith()..body = null).storeChanges(phone, since: note, transaction: tx),
    );
    expect((cleared.title, cleared.body), ("Kody", null));
    expect((await Note.db.findById(phone, note.id!))?.body, null);

    await phone.db.transaction((tx) => note.copyWith().storeChanges(phone, since: note, transaction: tx));
    expect((await Note.db.findById(phone, note.id!))?.body, null, reason: "nothing was written");
  });

  test("without the original row compares with the stored one", () async {
    final phone = await createLocalSession(_user);
    final note = await Note.db.insertRow(
      phone,
      Note(title: "Kody", updatedAt: DateTime.utc(2026), createdAt: DateTime.utc(2026)),
    );
    await phone.db.transaction((tx) => note.copyWith(title: "PIN").storeChanges(phone, transaction: tx));
    expect((await Note.db.findById(phone, note.id!))?.title, "PIN");
  });
}
