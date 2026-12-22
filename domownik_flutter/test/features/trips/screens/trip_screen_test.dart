import "dart:async";

import "package:clock/clock.dart";
import "package:domownik/features/trips/api/packing_provider.dart";
import "package:domownik/features/trips/api/trips_provider.dart";
import "package:domownik/features/trips/trips.dart";
import "package:domownik/features/trips/widgets/packing_line_row.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  final now = DateTime.utc(2026, 12, 22, 12);

  testWidgets("ticking an item keeps the list where it was scrolled to", (tester) async {
    await withClock(Clock.fixed(now), () async {
      final me = fixtureHouseholdState().me!;
      final trip = Trip(
        id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
        title: "Mazury",
        startsOn: DateTime.utc(2027, 1, 2),
        endsOn: DateTime.utc(2027, 1, 6),
        weatherUpdatedAt: now,
        createdAt: now,
      );
      final list = TripList(tripId: trip.id!, memberId: me.id!, supplyReserve: 1, createdAt: now);
      final packing = StreamController<({IList<TripList> lists, IList<TripItem> items})>();
      addTearDown(packing.close);
      packing.add((lists: [list].lock, items: const IListConst([])));
      var medicines = StreamController<IList<Medicine>>()..add(const IListConst([]));
      addTearDown(() => medicines.close());

      await pumpApp(
        tester,
        TripScreen(id: trip.id.toString(), onBack: () {}, onOpenRules: () {}),
        overrides: [
          ...widgetTestOverrides(),
          tripsProvider.overrideWith(
            (ref) => Stream.value([(trip: trip, start: trip.startsOn, end: trip.endsOn, event: null)].lock),
          ),
          // Only what the database would tell: the list itself is worked out by the real provider.
          tripPackingProvider(trip.id.toString()).overrideWith((ref) => packing.stream),
          packingRulesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          medicinesProvider.overrideWith((ref) => medicines.stream),
          supplyHistoryProvider.overrideWith(
            (ref) => Stream.value((usages: const IListConst([]), purchases: const IListConst([]))),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      position.jumpTo(position.maxScrollExtent - 200);
      await tester.pump();
      final before = position.pixels;
      expect(before, greaterThan(300));

      // The tick is stored and the database reports it, but working the list out again takes a few frames.
      final line = tester.widgetList<PackingLineRow>(find.byType(PackingLineRow)).last.line;
      unawaited(medicines.close());
      medicines = StreamController();
      ProviderScope.containerOf(tester.element(find.byType(TripScreen))).invalidate(medicinesProvider);
      packing.add((
        lists: [list].lock,
        items: [TripItem(tripId: trip.id!, memberId: me.id!, lineKey: line.key, packed: true, updatedAt: now)].lock,
      ));
      for (var frame = 0; frame < 10; frame++) {
        if (frame == 5) medicines.add(const IListConst([]));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(PackingLineRow), findsWidgets, reason: "frame $frame");
        expect(position.pixels, before, reason: "frame $frame");
      }

      final checkbox = find.descendant(of: find.byKey(ValueKey(line.key)).last, matching: find.byType(AppCheckbox));
      expect(tester.widget<AppCheckbox>(checkbox).value, isTrue);
    });
  });
}
