import "package:domownik/features/trips/api/trips_repository.dart";
import "package:domownik/features/trips/widgets/pick_medicines_sheet.dart";
import "package:domownik/features/trips/widgets/start_list_card.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _now = DateTime.utc(2026, 12, 22, 12);
final _household = fixtureHouseholdState();

class _FakeTripsRepository extends TripsRepository {
  final started = <List<String>>[];

  @override
  Future<void> startList(Trip trip, UuidValue memberId, {List<Medicine> medicines = const []}) async =>
      started.add([for (final medicine in medicines) medicine.name]);
}

Medicine _medicine(int n, String name, {UuidValue? member, MedicineKind kind = MedicineKind.medicine}) => Medicine(
  id: UuidValue.fromString("0190a0a0-0000-7000-8000-0000000000c$n"),
  name: name,
  kind: kind,
  memberId: member,
  createdAt: _now,
);

Future<_FakeTripsRepository> _pump(WidgetTester tester, List<Medicine> medicines) async {
  final repository = _FakeTripsRepository();
  final trip = Trip(
    id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
    title: "Mazury",
    startsOn: DateTime.utc(2027, 1, 2),
    endsOn: DateTime.utc(2027, 1, 6),
    createdAt: _now,
  );
  await pumpApp(
    tester,
    StartListCard(trip: trip, tripEnd: DateTime(2027, 1, 6), memberId: _household.me!.id!),
    overrides: [
      ...widgetTestOverrides(),
      tripsRepositoryProvider.overrideWith(() => repository),
      medicinesProvider.overrideWith((ref) => Stream.value(medicines.lock)),
    ],
  );
  await act.tap(spotText("Spakuj mnie"));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  final medicines = [
    _medicine(1, "Apap", member: _household.me!.id),
    _medicine(2, "Ibuprom"),
    _medicine(3, "Lek Oli", member: _household.others.first.id),
    _medicine(4, "Sensor", kind: MedicineKind.diabetes),
  ];

  testWidgets("asks for my and the shared medicines and starts the list with the ticked ones", (tester) async {
    final repository = await _pump(tester, medicines);
    spotText("Apap").existsOnce();
    spotText("Ibuprom").existsOnce();
    spotText("Lek Oli").doesNotExist();
    spotText("Sensor").doesNotExist();
    expect(repository.started, isEmpty);

    // The row and its checkbox both tick; a second tap takes the tick back.
    await act.tap(spotText("Ibuprom"));
    await act.tap(spot<AppCheckbox>().first());
    await act.tap(spotText("Apap"));
    await tester.pumpAndSettle();
    await act.tap(spotText("Utwórz listę"));
    await tester.pumpAndSettle();
    spot<PickMedicinesSheet>().doesNotExist();
    expect(repository.started, [
      ["Ibuprom"],
    ]);
  });

  testWidgets("closing the question starts nothing", (tester) async {
    final repository = await _pump(tester, medicines);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    spot<PickMedicinesSheet>().doesNotExist();
    expect(repository.started, isEmpty);
  });

  testWidgets("without medicines the list starts right away", (tester) async {
    final repository = await _pump(tester, [medicines.last]);
    spot<PickMedicinesSheet>().doesNotExist();
    expect(repository.started, [<String>[]]);
  });
}
