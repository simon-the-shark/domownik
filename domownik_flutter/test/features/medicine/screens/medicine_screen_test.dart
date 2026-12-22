import "package:clock/clock.dart";
import "package:domownik/features/medicine/api/diabetyk24_repository.dart";
import "package:domownik/features/medicine/medicine.dart";
import "package:domownik/features/medicine/models/diabetyk24_order.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/widgets/app_button.dart";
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
        MedicineScreen(onBack: () {}, onConnectDiabetyk24: () {}),
        overrides: [
          ...widgetTestOverrides(),
          diabetyk24Provider.overrideWith(_SignedOutDiabetyk24.new),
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
                  stock: 0,
                  wearDays: 10,
                  inUseSince: DateTime.utc(2026, 12),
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
                  quantity: "20 sasz.",
                  stock: 3,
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
      spotText(t.medicine.supplies.tooFew).existsOnce();
      spotText("${t.medicine.supplies.change(when: t.common.inDays(n: 6))} · ${t.medicine.supplies.short(n: 3)}")
          .existsOnce();
      spotTextWhere((text) => text.contains(t.medicine.supplies.stock(n: 0))).existsOnce();
      spot<AppButton>().withChild(spotText(t.medicine.supplies.used)).existsOnce();
      await tester.dragUntilVisible(
        find.text(t.medicine.diabetyk24.connect),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      spot<AppButton>().withChild(spotText(t.medicine.diabetyk24.connect)).existsOnce();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
      await tester.pump();

      await act.tap(spotText(t.medicine.tabs.medicines(n: 2)));
      await tester.pump();
      spotText(t.medicine.medicines.expiredHint).existsOnce();
      spotText("Apap").existsOnce();
      spotTextWhere((text) => text.contains("20 sasz. · ${t.medicine.supplies.stock(n: 3)}")).existsOnce();
      // Only the counted medicine can have a new piece opened.
      spot<AppButton>().withChild(spotText(t.medicine.supplies.used)).existsOnce();

      await tester.enterText(find.byType(EditableText), "para");
      await tester.pump();
      spotText("Ibuprofen").doesNotExist();
      spotText("Apap").existsOnce();

      // Another box bought: editing offers to add its pieces to the stock.
      await act.tap(spotText("Apap"));
      await tester.pumpAndSettle();
      final addPack = find.text(t.medicine.sheet.addPack(n: 20));
      await tester.ensureVisible(addPack);
      await tester.pumpAndSettle();
      await tester.tap(addPack);
      await tester.pump();
      expect(find.text("23"), findsOneWidget);
    });
  });
}

class _SignedOutDiabetyk24 extends Diabetyk24 {
  @override
  Future<Diabetyk24Status> build() async => (
    connected: false,
    orders: const <Diabetyk24Order>[],
    checkedAt: null,
    problem: null,
    dismissed: const ISetConst<String>({}),
    added: const IListConst<String>([]),
  );

  @override
  Future<void> refresh({bool force = false}) async {}
}
