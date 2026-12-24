import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart" show StringCharacters;
import "package:freezed_annotation/freezed_annotation.dart";

import "../config/household_config.dart";
import "../utils/dates.dart";
import "../utils/month_key.dart";
import "../utils/vacant_slot.dart";
import "person_slot.dart";
import "person_tone.dart";

part "household_state.freezed.dart";

/// The household as seen by the signed-in user: the household row (null before onboarding), the people in it and the
/// ones who left. Those who left keep their name and side of the settlement in what is already written, and show up
/// nowhere else.
@freezed
abstract class HouseholdState with _$HouseholdState {
  const factory HouseholdState({
    required UuidValue userId,
    Household? household,
    @Default(IListConst([])) IList<Member> members,
    @Default(IListConst([])) IList<Member> departed,
    @Default(IListConst([])) IList<HouseholdRatio> ratios,
  }) = _HouseholdState;

  const HouseholdState._();

  /// From every member row of the household ([Member.leftAt] tells who is gone).
  factory HouseholdState.of({
    required UuidValue userId,
    required Household? household,
    required Iterable<Member> all,
    Iterable<HouseholdRatio> ratios = const [],
  }) => HouseholdState(
    userId: userId,
    household: household,
    members: all.where((member) => member.leftAt == null).toIList(),
    departed: all.where((member) => member.leftAt != null).toIList(),
    ratios: ratios.toIList(),
  );

  Member? get me => members.where((m) => m.userId == userId).firstOrNull;

  /// Whether there is a household with the signed-in person in it: onboarding is over.
  bool get joined => household != null && me != null;

  /// Everyone in the household except the signed-in person, in joining order.
  IList<Member> get others => members.where((m) => m.userId != userId).toIList();

  /// The other person of the settlement: B for A, A for B. Null for members outside the settlement (and while alone).
  Member? get partner => switch (slotOf(me?.id)) {
    PersonSlot.a => memberBySlot(MemberSlot.b),
    PersonSlot.b => memberBySlot(MemberSlot.a),
    null => null,
  };

  /// Whether A and B are both here, so there is a balance between them to show.
  bool get hasSettlingPair => memberBySlot(MemberSlot.a) != null && memberBySlot(MemberSlot.b) != null;

  /// Whether the signed-in person settles the expenses (A or B). Others see expenses, but no balance.
  bool get iSettle => slotOf(me?.id) != null;

  /// Who pays a new expense by default: the signed-in person when they settle, else the joint account (null).
  UuidValue? get defaultPayerId => iSettle ? me?.id : null;

  /// Whether one more person can join (the server checks it too).
  bool get hasRoom => members.length < HouseholdConfig.maxMembers;

  /// The month the household was created in ([monthKey]); nothing to settle before it. Null before onboarding.
  String? get firstMonth => switch (household) {
    final household? => monthKey(household.createdAt.toLocal()),
    null => null,
  };

  /// Basis points of person A's share (6000 = 60/40) in [month] ([monthKey]): the ratio set from the latest month up to
  /// it, else the one the household started with. The newest one when two phones set the same month offline.
  int ratioIn(String month) {
    HouseholdRatio? latest;
    for (final ratio in ratios) {
      // Month keys sort as strings.
      if (ratio.fromMonth.compareTo(month) > 0) continue;
      final order = latest == null ? 1 : ratio.fromMonth.compareTo(latest.fromMonth);
      if (order > 0 || (order == 0 && ratio.createdAt.isAfter(latest!.createdAt))) latest = ratio;
    }
    return latest?.ratioA ?? household?.ratioA ?? HouseholdConfig.defaultRatioA;
  }

  /// The ratios set from a later month on, by month.
  List<HouseholdRatio> get plannedRatios {
    final now = monthKey(today());
    final months = {
      for (final ratio in ratios)
        if (ratio.fromMonth.compareTo(now) > 0) ratio.fromMonth,
    }.toList()..sort();
    return [
      for (final month in months)
        ratios.where((ratio) => ratio.fromMonth == month).reduce((a, b) => b.createdAt.isAfter(a.createdAt) ? b : a),
    ];
  }

  /// [ratioIn] this month.
  int get ratioA => ratioIn(monthKey(today()));

  /// The person with [id], also one who left: who paid, added or checked something stays known.
  Member? memberById(UuidValue? id) =>
      id == null ? null : members.followedBy(departed).where((m) => m.id == id).firstOrNull;

  /// The person in [slot] now; the earliest one when two phones gave the same slot while offline.
  Member? memberBySlot(MemberSlot slot) => members.where((m) => m.slot == slot).firstOrNull;

  /// The person in [slot], or the last one who was in it when nobody is now. For screens about past expenses and
  /// settlements.
  Member? settlerBySlot(MemberSlot slot) =>
      memberBySlot(slot) ??
      departed.sort((a, b) => a.leftAt!.compareTo(b.leftAt!)).where((m) => m.slot == slot).lastOrNull;

  /// The member's side in the settlement. Null for the joint account, members outside the settlement and a second
  /// A or B (two people joining offline at once): those count as household members only. Someone who left keeps their
  /// side, so months already settled don't change.
  PersonSlot? slotOf(UuidValue? memberId) {
    if (memberId == null) return null;
    if (memberBySlot(MemberSlot.a)?.id == memberId) return PersonSlot.a;
    if (memberBySlot(MemberSlot.b)?.id == memberId) return PersonSlot.b;
    return switch (departed.where((m) => m.id == memberId).firstOrNull?.slot) {
      MemberSlot.a => PersonSlot.a,
      MemberSlot.b => PersonSlot.b,
      MemberSlot.other || null => null,
    };
  }

  /// Whether [member] can be given a side of the settlement: they have none and somebody's is free. For the one who
  /// still settles to decide, or for anyone when nobody does.
  bool canSettleWith(Member member) =>
      slotOf(member.id) == null &&
      vacantSlot(members) != null &&
      (iSettle || (memberBySlot(MemberSlot.a) == null && memberBySlot(MemberSlot.b) == null));

  /// Whether the signed-in person may take [member] out of the household: A anyone, B everyone but A, the others nobody.
  /// Keep in step with `HouseholdEndpoint.removeMember`.
  bool canRemove(Member member) =>
      member.id != me?.id &&
      switch (slotOf(me?.id)) {
        PersonSlot.a => true,
        PersonSlot.b => slotOf(member.id) != PersonSlot.a,
        null => false,
      };

  /// The member's colour (see [PersonTone]).
  PersonTone toneOf(Member member) => switch (slotOf(member.id)) {
    PersonSlot.a => PersonTone.a,
    PersonSlot.b => PersonTone.b,
    null => member.outsideTone,
  };
}

extension SettlerNamesX on HouseholdState? {
  /// The names of A and B, also of someone who left, for screens about past expenses and settlements. "A" and "B"
  /// where nobody has joined yet.
  ({String a, String b}) get settlerNames =>
      (a: this?.settlerBySlot(MemberSlot.a)?.name ?? "A", b: this?.settlerBySlot(MemberSlot.b)?.name ?? "B");
}

extension MemberX on Member {
  /// The colour from the member row alone. A member outside the settlement gets C or D from their id, so it is the same
  /// on every phone; use [HouseholdState.toneOf] where the household is at hand.
  PersonTone get tone => switch (slot) {
    MemberSlot.a => PersonTone.a,
    MemberSlot.b => PersonTone.b,
    MemberSlot.other => outsideTone,
  };

  /// C or D for a person outside the settlement, from their id.
  PersonTone get outsideTone => (id?.toBytes().last ?? 0).isEven ? PersonTone.c : PersonTone.d;

  String get initial => name.isEmpty ? "?" : name.characters.first.toUpperCase();
}
