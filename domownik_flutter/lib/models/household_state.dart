import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart" show StringCharacters;
import "package:freezed_annotation/freezed_annotation.dart";

import "../utils/month_key.dart";
import "person_slot.dart";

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

  Member? get partner => members.where((m) => m.userId != userId).firstOrNull;

  /// The month the household was created in ([monthKey]); nothing to settle before it. Null before onboarding.
  String? get firstMonth => switch (household) {
    final household? => monthKey(household.createdAt.toLocal()),
    null => null,
  };

  /// Basis points of person A's share (6000 = 60/40).
  int get ratioA => household?.ratioA ?? 5000;

  Member? memberById(UuidValue? id) => id == null ? null : members.where((m) => m.id == id).firstOrNull;

  Member? memberBySlot(MemberSlot slot) => members.where((m) => m.slot == slot).firstOrNull;

  PersonSlot? slotOf(UuidValue? memberId) => switch (memberById(memberId)?.slot) {
    MemberSlot.a => PersonSlot.a,
    MemberSlot.b => PersonSlot.b,
    null => null,
  };
}

extension MemberX on Member {
  PersonSlot get personSlot => slot == MemberSlot.a ? PersonSlot.a : PersonSlot.b;

  String get initial => name.isEmpty ? "?" : name.characters.first.toUpperCase();
}
