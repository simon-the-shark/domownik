import "package:domownik/features/trips/api/packing_provider.dart";
import "package:domownik/features/trips/api/trips_repository.dart";
import "package:domownik/features/trips/utils/packing.dart";
import "package:domownik/features/trips/widgets/add_medicines_button.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _now = DateTime.utc(2026, 12, 22, 12);
final _me = fixtureHouseholdState().me!.id!;
final _tripId = UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001");

class _FakeTripsRepository extends TripsRepository {
  final added = <String>[];

  @override
  Future<void> addMedicines(Trip trip, UuidValue memberId, List<Medicine> medicines) async =>
      added.addAll([for (final medicine in medicines) medicine.name]);
}

Medicine _medicine(int n, String name) => Medicine(
  id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000c$n"),
  name: name,
  kind: MedicineKind.medicine,
  createdAt: _now,
);

PackingLine _line(Medicine medicine, {bool skipped = false}) => PackingLine(
  key: medicineLineKey(medicine.id!),
  name: medicine.name,
  category: PackingCategory.health,
  computed: 1,
  reason: const MedicineReason(expiresOn: null),
  item: TripItem(tripId: _tripId, memberId: _me, skipped: skipped, updatedAt: _now),
);

Future<_FakeTripsRepository> _pump(WidgetTester tester, List<Medicine> medicines, List<PackingLine>? lines) async {
  final repository = _FakeTripsRepository();
  final trip = Trip(id: _tripId, title: "Mazury", startsOn: _now, endsOn: _now, createdAt: _now);
  await pumpApp(
    tester,
    AddMedicinesButton(trip: trip, tripEnd: _now, tripId: "$_tripId", memberId: _me),
    overrides: [
      ...widgetTestOverrides(),
      tripsRepositoryProvider.overrideWith(() => repository),
      medicinesProvider.overrideWith((ref) => Stream.value(medicines.lock)),
      packingListProvider("$_tripId", _me).overrideWith((ref) => Future.syncValue(lines)),
    ],
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  final (apap, ibuprom, smecta) = (_medicine(1, "Apap"), _medicine(2, "Ibuprom"), _medicine(3, "Smecta"));

  testWidgets("offers the medicines not on the list yet and the ones left out", (tester) async {
    final repository = await _pump(tester, [apap, ibuprom, smecta], [_line(apap), _line(ibuprom, skipped: true)]);
    await act.tap(spotText("Dodaj leki"));
    await tester.pumpAndSettle();
    spotText("Apap").doesNotExist();
    spotText("Smecta").existsOnce();
    await act.tap(spotText("Ibuprom"));
    await act.tap(spotText("Dodaj do listy"));
    await tester.pumpAndSettle();
    expect(repository.added, ["Ibuprom"]);
  });

  testWidgets("no button without a list", (tester) async {
    await _pump(tester, [apap], null);
    spotText("Dodaj leki").doesNotExist();
  });

  testWidgets("no button once every medicine is on the list", (tester) async {
    await _pump(tester, [apap], [_line(apap)]);
    spotText("Dodaj leki").doesNotExist();
  });
}
