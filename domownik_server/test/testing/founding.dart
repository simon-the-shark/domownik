import "package:domownik_server/src/household/founding_policy.dart";
import "package:domownik_server/src/household/household_endpoint.dart";
import "package:test/test.dart";

/// Lets every test of the file start households. By default only the first person on a server may, and the tests share
/// one database.
void letAnyoneFound() {
  setUpAll(() => HouseholdEndpoint.founding = FoundingPolicy.everyone);
  tearDownAll(() => HouseholdEndpoint.founding = const FoundingPolicy({}));
}
