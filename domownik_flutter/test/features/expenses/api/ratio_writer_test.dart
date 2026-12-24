import "package:clock/clock.dart";
import "package:domownik/features/expenses/api/ratio_writer.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/utils/dates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("a ratio from a month on splits the open months again, and undo puts everything back", () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 20, 12)), () async {
      final fake = await FakeHousehold.create();
      final session = fake.session;
      Future<Expense> add(DateTime day, {ExpenseCategory category = ExpenseCategory.groceries}) => Expense.db.insertRow(
        session,
        Expense(
          title: "Zakupy",
          amount: 1000,
          currency: "PLN",
          category: category,
          spentOn: storeDay(day),
          payerId: fake.me.id,
          split: SplitKind.household,
          shareA: 600,
          shareB: 400,
          createdAt: clock.now().toUtc(),
        ),
      );
      final october = await add(DateTime(2026, 10, 5));
      final closed = await add(DateTime(2026, 11, 5));
      final december = await add(DateTime(2026, 12, 5));
      final rent = await add(DateTime(2026, 12, 6), category: ExpenseCategory.home);
      await Settlement.db.insertRow(
        session,
        Settlement(month: "2026-11", balanceA: 400, ratioA: 6000, closedAt: DateTime.utc(2026, 12)),
      );
      await CategoryRatio.db.insertRow(
        session,
        CategoryRatio(category: ExpenseCategory.home, ratioA: 6000, createdAt: DateTime.utc(2026)),
      );
      await HouseholdRatio.db.insertRow(
        session,
        HouseholdRatio(fromMonth: "2027-02", ratioA: 8000, createdAt: DateTime.utc(2026, 12)),
      );
      final container = fake.container();
      final writer = container.read(ratioWriterProvider.notifier);
      Future<List<int>> shares() async => [
        for (final expense in [october, closed, december, rent])
          (await Expense.db.findById(session, expense.id!))!.shareA,
      ];
      Future<List<int>> ratios() async {
        final rows = await HouseholdRatio.db.find(session);
        final state = HouseholdState.of(
          userId: fake.userId,
          household: (await Household.db.find(session)).single,
          all: await Member.db.find(session),
          ratios: rows,
        );
        return [
          for (final month in ["2026-10", "2026-11", "2026-12", "2027-03"]) state.ratioIn(month),
        ];
      }

      expect(await ratios(), [6000, 6000, 6000, 8000]);
      final change = await writer.setFrom("2026-11", 5000);

      expect(await shares(), [600, 600, 500, 600]);
      expect(await ratios(), [6000, 5000, 5000, 5000]);

      await writer.undo(change);
      expect(await shares(), [600, 600, 600, 600]);
      expect(await ratios(), [6000, 6000, 6000, 8000]);

      // Set again for the same month: the row taken back comes back.
      await writer.setFrom("2026-11", 7000);
      expect(await ratios(), [6000, 7000, 7000, 7000]);
      expect(await shares(), [600, 600, 700, 600]);
    });
  });
}
