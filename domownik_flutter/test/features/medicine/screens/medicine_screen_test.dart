import "package:clock/clock.dart";
import "package:domownik/features/medicine/medicine.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the next purchase, the ending prescription and the other medicines", (tester) async {
    usePhoneSize(tester);
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        MedicineScreen(onBack: () {}),
        overrides: [
          ...widgetTestOverrides(),
          medicinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                Medicine(
                  name: "Sensory",
                  kind: MedicineKind.diabetes,
                  nextPurchaseOn: DateTime.utc(2026, 12, 14),
                  earliestPurchaseOn: DateTime.utc(2026, 12, 10),
                  prescriptionExpiresOn: DateTime.utc(2026, 12, 28),
                  location: "szafka",
                  createdAt: DateTime.utc(2026),
                ),
                Medicine(
                  name: "Ibuprofen",
                  kind: MedicineKind.medicine,
                  substance: "ibuprofen",
                  expiresOn: DateTime.utc(2026, 11),
                  createdAt: DateTime.utc(2026),
                ),
                Medicine(
                  name: "Apap",
                  kind: MedicineKind.medicine,
                  substance: "paracetamol",
                  expiresOn: DateTime.utc(2027, 8),
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spotText(t.common.inDays(n: 9)).existsAtLeastOnce();
      spotText(t.medicine.next.detailEarliest(name: "Sensory", day: "14 grudnia", earliest: "10 grudnia")).existsOnce();
      spotText(t.medicine.prescription.ending(name: "Sensory", when: t.common.inDays(n: 23))).existsOnce();
      spotText(t.medicine.supplies.title).existsOnce();

      await act.tap(spotText(t.medicine.tabs.medicines(n: 2)));
      await tester.pump();
      spotText(t.medicine.medicines.expiredHint).existsOnce();
      spotText("Apap").existsOnce();

      await tester.enterText(find.byType(EditableText), "para");
      await tester.pump();
      spotText("Ibuprofen").doesNotExist();
      spotText("Apap").existsOnce();
    });
  });
}
