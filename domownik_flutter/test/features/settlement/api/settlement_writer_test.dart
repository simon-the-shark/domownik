import "package:domownik/features/settlement/api/settlement_writer.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("the month closes when both approve the same balance; reopening removes the approvals", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final writer = container.read(settlementWriterProvider.notifier);

    final first = await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 0);
    expect(first, isNull);
    expect(await Settlement.db.count(fake.session), 0);

    // Ola approved a different balance: no closing.
    await SettlementApproval.db.insertRow(
      fake.session,
      SettlementApproval(month: "2026-11", memberId: fake.partner.id!, balanceA: 6000, approvedAt: DateTime.utc(2026)),
    );
    expect(await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 0), isNull);
    expect(
      (await SettlementApproval.db.find(fake.session)).where((approval) => approval.memberId == fake.me.id),
      hasLength(1),
    );

    // Now she approves the same one.
    await SettlementApproval.db.deleteWhere(fake.session, where: (t) => t.memberId.equals(fake.partner.id));
    await SettlementApproval.db.insertRow(
      fake.session,
      SettlementApproval(month: "2026-11", memberId: fake.partner.id!, balanceA: 6200, approvedAt: DateTime.utc(2026)),
    );
    final closed = await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 150);
    expect(closed?.balanceA, 6200);
    expect(closed?.correctionA, 150);

    final removed = await writer.reopen(closed!);
    expect(removed, hasLength(2));
    expect(await Settlement.db.count(fake.session), 0);
    expect(await SettlementApproval.db.count(fake.session), 0);

    await writer.restore(closed, removed);
    expect(await Settlement.db.count(fake.session), 1);
    expect(await SettlementApproval.db.count(fake.session), 2);
  });

  test("the month closes right away once the other person has left", () async {
    final fake = await FakeHousehold.create();
    await Member.db.updateRow(fake.session, fake.partner.copyWith(leftAt: DateTime.utc(2026, 12)));
    final writer = fake.container().read(settlementWriterProvider.notifier);

    final closed = await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 0);

    expect(closed?.balanceA, 6200);
  });

  test("a month the other phone closed is not closed again here", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(settlementWriterProvider.notifier);
    // The other phone's settlement of the same month, synced in.
    final theirs = await Settlement.db.insertRow(
      fake.session,
      Settlement(month: "2026-10", balanceA: 100, ratioA: 6000, closedAt: DateTime.utc(2026, 11)),
    );

    final closed = await writer.close(month: "2026-10", balanceA: 100, ratioA: 6000, correctionA: 0);
    expect(closed.id, theirs.id);
    expect(await Settlement.db.count(fake.session), 1);

    await writer.reopen(closed);
    expect(await Settlement.db.count(fake.session), 0);
  });

  test("only A and B settle: a third member's approval neither counts nor closes the month", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(settlementWriterProvider.notifier);
    final kid = await Member.db.insertRow(
      fake.session,
      Member(userId: const Uuid().v7obj(), name: "Kuba", slot: MemberSlot.other, joinedAt: DateTime.utc(2027)),
    );
    await SettlementApproval.db.insertRow(
      fake.session,
      SettlementApproval(month: "2026-11", memberId: kid.id!, balanceA: 6200, approvedAt: DateTime.utc(2026)),
    );

    expect(await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 0), isNull);
    expect(await Settlement.db.count(fake.session), 0);

    await SettlementApproval.db.insertRow(
      fake.session,
      SettlementApproval(month: "2026-11", memberId: fake.partner.id!, balanceA: 6200, approvedAt: DateTime.utc(2026)),
    );
    expect(await writer.approve(month: "2026-11", balanceA: 6200, ratioA: 6000, correctionA: 0), isNotNull);
  });

  test("a member outside the settlement cannot approve", () async {
    final fake = await FakeHousehold.create();
    // The signed-in person is not A here: turn them into a member outside the settlement.
    await Member.db.updateRow(fake.session, fake.me.copyWith(slot: MemberSlot.other));
    await Member.db.insertRow(
      fake.session,
      Member(userId: const Uuid().v7obj(), name: "Ania", slot: MemberSlot.a, joinedAt: DateTime.utc(2026)),
    );
    final writer = fake.container().read(settlementWriterProvider.notifier);

    expect(await writer.approve(month: "2026-11", balanceA: 0, ratioA: 6000, correctionA: 0), isNull);
    expect(await SettlementApproval.db.count(fake.session), 0);
  });
}
