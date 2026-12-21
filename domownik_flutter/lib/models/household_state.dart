import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart" show StringCharacters;
import "package:freezed_annotation/freezed_annotation.dart";

import "../config/household_config.dart";
import "../utils/month_key.dart";
import "person_slot.dart";
import "person_tone.dart";

part "household_state.freezed.dart";

/// The household as seen by the signed-in user: the household row (null before onboarding) and its members.
@freezed
abstract class HouseholdState with _$HouseholdState {
  const factory HouseholdState({
    required UuidValue userId,
    Household? household,
    @Default(IListConst([])) IList<Member> members,
  }) = _HouseholdState;

  const HouseholdState._();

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

  /// Basis points of person A's share (6000 = 60/40).
  int get ratioA => household?.ratioA ?? 5000;

  Member? memberById(UuidValue? id) => id == null ? null : members.where((m) => m.id == id).firstOrNull;

  /// The person in [slot]; the earliest one when two phones gave the same slot while offline.
  Member? memberBySlot(MemberSlot slot) => members.where((m) => m.slot == slot).firstOrNull;

  /// The member's side in the settlement. Null for the joint account, members outside the settlement and a second
  /// A or B (two people joining offline at once): those count as household members only.
  PersonSlot? slotOf(UuidValue? memberId) {
    if (memberId == null) return null;
    if (memberBySlot(MemberSlot.a)?.id == memberId) return PersonSlot.a;
    if (memberBySlot(MemberSlot.b)?.id == memberId) return PersonSlot.b;
    return null;
  }

  /// The member's colour (see [PersonTone]).
  PersonTone toneOf(Member member) => switch (slotOf(member.id)) {
    PersonSlot.a => PersonTone.a,
    PersonSlot.b => PersonTone.b,
    null => member.outsideTone,
  };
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
