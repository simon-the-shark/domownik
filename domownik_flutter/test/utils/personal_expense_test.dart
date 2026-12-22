import "package:domownik/models/household_state.dart";
import "package:domownik/utils/personal_expense.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final me = UuidValue.fromString("01900000-0000-7000-8000-000000000001");
  final partner = UuidValue.fromString("01900000-0000-7000-8000-000000000002");
  final user = UuidValue.fromString("01900000-0000-7000-8000-000000000003");
  final household = HouseholdState(
    userId: user,
    members: [
      Member(id: me, userId: user, name: "Szymon", slot: MemberSlot.a, joinedAt: DateTime.utc(2026)),
      Member(
        id: partner,
        userId: UuidValue.fromString("01900000-0000-7000-8000-000000000004"),
        name: "Ola",
        slot: MemberSlot.b,
        joinedAt: DateTime.utc(2026),
      ),
    ].toIList(),
  );

  Expense expense({required UuidValue payer, required SplitKind split, int amount = 1000}) => Expense(
    title: "x",
    amount: amount,
    currency: "PLN",
    category: ExpenseCategory.cosmetics,
    spentOn: DateTime.utc(2026, 12),
    payerId: payer,
    split: split,
    shareA: split == SplitKind.onlyA ? amount : 0,
    shareB: split == SplitKind.onlyA ? 0 : amount,
    createdAt: DateTime.utc(2026),
  );

  test("the partner's own personal expenses collapse to a sum; what I paid for them stays visible", () {
    final hers = expense(payer: partner, split: SplitKind.onlyB, amount: 2500);
    final mineForHer = expense(payer: me, split: SplitKind.onlyB, amount: 400);
    expect(isPartnerPersonal(hers, household), isTrue);
    expect(isPartnerPersonal(mineForHer, household), isFalse);
    expect(partnerPersonalTotal([hers, mineForHer], household), (sum: 2500, name: "Ola"));
  });

  test("a member outside the settlement sees the personal expenses of both A and B only as a sum", () {
    final kidUser = UuidValue.fromString("01900000-0000-7000-8000-000000000005");
    final asKid = household.copyWith(
      userId: kidUser,
      members: [
        ...household.members,
        Member(userId: kidUser, name: "Kuba", slot: MemberSlot.other, joinedAt: DateTime.utc(2026, 2)),
      ].toIList(),
    );
    final mine = expense(payer: me, split: SplitKind.onlyA, amount: 700);
    final hers = expense(payer: partner, split: SplitKind.onlyB, amount: 2500);
    final shared = expense(payer: partner, split: SplitKind.household, amount: 900);
    expect(isPartnerPersonal(mine, asKid), isTrue);
    expect(isPartnerPersonal(hers, asKid), isTrue);
    expect(isPartnerPersonal(shared, asKid), isFalse);
    expect(partnerPersonalTotal([mine, hers, shared], asKid), (sum: 3200, name: "Szymon, Ola"));
  });
}
