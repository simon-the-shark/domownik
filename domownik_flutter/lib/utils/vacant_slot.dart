import "package:domownik_client/domownik_client.dart";

/// The side of the settlement nobody in the household has, A's first: whoever joins next takes it. Null while both are
/// taken. [members] may include people who left.
MemberSlot? vacantSlot(Iterable<Member> members) {
  final taken = {
    for (final member in members)
      if (member.leftAt == null) member.slot,
  };
  return const [MemberSlot.a, MemberSlot.b].where((slot) => !taken.contains(slot)).firstOrNull;
}
