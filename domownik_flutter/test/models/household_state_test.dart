import "package:domownik/models/household_state.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/models/person_tone.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  UuidValue id(int n) => UuidValue.fromString("01900000-0000-7000-8000-${n.toString().padLeft(12, "0")}");
  Member member(int n, MemberSlot slot, String name) =>
      Member(id: id(n), userId: id(100 + n), name: name, slot: slot, joinedAt: DateTime.utc(2026, 1, n));

  final a = member(1, MemberSlot.a, "Szymon");
  final b = member(2, MemberSlot.b, "Ola");
  final kid = member(3, MemberSlot.other, "Kuba");
  final grandma = member(4, MemberSlot.other, "Babcia");
  final members = [a, b, kid, grandma].lock;

  HouseholdState signedInAs(Member me, [IList<Member>? list]) =>
      HouseholdState(userId: me.userId, members: list ?? members);

  test("A and B settle with each other; later members are outside the settlement", () {
    final asA = signedInAs(a);
    expect(asA.partner, b);
    expect(asA.iSettle, isTrue);
    expect(asA.defaultPayerId, a.id);
    expect(asA.others, [b, kid, grandma]);
    expect(asA.slotOf(kid.id), isNull);
    expect(asA.slotOf(b.id), PersonSlot.b);

    expect(signedInAs(b).partner, a);
  });

  test("a member outside the settlement has no partner and pays from the joint account by default", () {
    final asKid = signedInAs(kid);
    expect(asKid.partner, isNull);
    expect(asKid.iSettle, isFalse);
    expect(asKid.defaultPayerId, isNull);
    expect(asKid.others, [a, b, grandma]);
  });

  test("colours: A cobalt, B mustard, the others clay or sage, the same on every phone", () {
    final state = signedInAs(a);
    expect(state.toneOf(a), PersonTone.a);
    expect(state.toneOf(b), PersonTone.b);
    expect([PersonTone.c, PersonTone.d], contains(state.toneOf(kid)));
    expect(state.toneOf(kid), kid.tone);
    expect(signedInAs(grandma).toneOf(kid), state.toneOf(kid));
  });

  test("two people who joined as B offline at once: the earlier one is B, the other only a household member", () {
    final late = member(5, MemberSlot.b, "Ala");
    final state = signedInAs(a, [a, b, late].lock);
    expect(state.slotOf(b.id), PersonSlot.b);
    expect(state.slotOf(late.id), isNull);
    expect(state.partner, b);
    expect([PersonTone.c, PersonTone.d], contains(state.toneOf(late)));
    expect(signedInAs(late, [a, b, late].lock).iSettle, isFalse);
  });

  test("someone who left is gone from the household, but keeps their name and side in what is already written", () {
    final left = b.copyWith(leftAt: DateTime.utc(2026, 2));
    final state = HouseholdState.of(userId: a.userId, household: null, all: [a, left, kid]);

    expect(state.members, [a, kid]);
    expect(state.others, [kid]);
    expect(state.partner, isNull);
    expect(state.memberBySlot(MemberSlot.b), isNull);
    expect(state.hasSettlingPair, isFalse);
    expect(state.memberById(b.id)?.name, "Ola");
    expect(state.settlerBySlot(MemberSlot.b)?.name, "Ola");
    expect(state.slotOf(b.id), PersonSlot.b, reason: "their past expenses still count as B's");

    final next = member(6, MemberSlot.b, "Ala");
    final after = HouseholdState.of(userId: a.userId, household: null, all: [a, left, kid, next]);
    expect(after.partner, next);
    expect(after.settlerBySlot(MemberSlot.b), next);
    expect(after.slotOf(next.id), PersonSlot.b);
    expect(after.slotOf(b.id), PersonSlot.b);
  });

  test("room for new people up to the limit", () {
    expect(signedInAs(a).hasRoom, isTrue);
    final full = [for (var n = 1; n <= 8; n++) member(n, n == 1 ? MemberSlot.a : MemberSlot.other, "$n")].lock;
    expect(signedInAs(full.first, full).hasRoom, isFalse);
  });
}
