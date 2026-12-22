import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/balance_label.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/fake_household.dart";

void main() {
  final household = fixtureHouseholdState();
  final b = t.today.balance;

  test("seen by A, by B and by someone outside the settlement", () {
    expect(balanceLabel(500, household), (amount: 500, label: b.owesYou(name: "Ola")));
    expect(balanceLabel(0, household), (amount: 0, label: b.settled));
    final other = household.copyWith(userId: household.members[1].userId);
    expect(balanceLabel(500, other), (amount: -500, label: b.youOwe(name: "Szymon")));
    final guest = household.copyWith(userId: household.household!.id!);
    expect(balanceLabel(-500, guest), (amount: -500, label: b.othersOwe(from: "Szymon", to: "Ola")));
  });
}
