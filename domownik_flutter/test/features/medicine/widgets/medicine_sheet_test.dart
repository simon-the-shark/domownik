import "package:clock/clock.dart";
import "package:domownik/features/medicine/api/medicine_repository.dart";
import "package:domownik/features/medicine/widgets/medicine_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:domownik_client/domownik_client.dart" hide MedicineRepository;
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _Registry extends MedicineRepository {
  @override
  Future<MedicinePack?> findPack(String gtin) async => switch (gtin) {
    "05909990022991" => MedicinePack(
      gtin: gtin,
      name: "Apap",
      substance: "Paracetamolum",
      strength: "500 mg",
      contents: "24 tabl.",
    ),
    "05909990000005" => MedicinePack(gtin: gtin, name: "Fiasp", contents: "5 × 3 ml"),
    _ => null,
  };
}

class _Offline extends MedicineRepository {
  @override
  Future<MedicinePack?> findPack(String gtin) async => throw Exception("offline");
}

/// The year of the expiry date shows only when it is not the current one.
final _clock = Clock.fixed(DateTime(2026, 12, 3, 9));

Future<void> _pump(WidgetTester tester, MedicineRepository Function() repository, String gtin) async {
  usePhoneSize(tester);
  await pumpApp(
    tester,
    MedicineSheet(
      medicine: null,
      code: (gtin: gtin, expires: DateTime(2027, 12, 31), batch: "AB12"),
      kind: MedicineKind.medicine,
      household: fixtureHouseholdState(),
      onDeleted: (_, _) {},
    ),
    overrides: [...widgetTestOverrides(), medicineRepositoryProvider.overrideWith(repository)],
  );
  await tester.pump();
  await tester.pump();
}

String _stock(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byWidgetPredicate((widget) => widget is AppTextField && widget.label == t.medicine.sheet.piecesLabel),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void main() {
  testWidgets(
    "a scanned code fills the medicine from the register",
    (tester) => withClock(_clock, () async {
      await _pump(tester, _Registry.new, "05909990022991");
      spotText(t.medicine.sheet.barcodeFound).existsOnce();
      spotText("Apap").existsAtLeastOnce();
      spotText("Paracetamolum").existsAtLeastOnce();
      spotText("500 mg").existsAtLeastOnce();
      spotText("24 tabl.").existsAtLeastOnce();
      expect(_stock(tester), isEmpty, reason: "tablets are not counted one by one");
      expect(find.text(t.medicine.sheet.addPack(n: 24)), findsNothing);
      spotTextWhere((text) => text.contains("2027")).existsAtLeastOnce();
    }),
  );

  testWidgets("a box of cartridges fills the stock with their number, another box adds to it", (tester) async {
    await _pump(tester, _Registry.new, "05909990000005");
    spotText("5 × 3 ml").existsAtLeastOnce();
    expect(_stock(tester), "5");

    final addPack = find.text(t.medicine.sheet.addPack(n: 5));
    await tester.ensureVisible(addPack);
    await tester.pump();
    await tester.tap(addPack);
    await tester.pump();
    expect(_stock(tester), "10");
  });

  testWidgets(
    "an unknown code keeps the expiry date from the 2D code",
    (tester) => withClock(_clock, () async {
      await _pump(tester, _Registry.new, "05909990099999");
      spotText(t.medicine.sheet.barcodeUnknownExpiry).existsOnce();
      spotTextWhere((text) => text.contains("2027")).existsAtLeastOnce();
    }),
  );

  testWidgets("offline: the expiry date stays and the sheet says the register is unreachable", (tester) async {
    await _pump(tester, _Offline.new, "05909990022991");
    spotText(t.medicine.sheet.barcodeOfflineExpiry).existsOnce();
  });

  testWidgets(
    "a photo of the box fills the name and the expiry date and is attached",
    (tester) => withClock(_clock, () async {
      usePhoneSize(tester);
      await pumpApp(
        tester,
        MedicineSheet(
          medicine: null,
          photo: fakePhoto("pudelko.jpg"),
          kind: MedicineKind.medicine,
          household: fixtureHouseholdState(),
          onDeleted: (_, _) {},
        ),
        overrides: [
          ...widgetTestOverrides(
            assistant: FakeAssistant(() => MedicineBoxReading(name: "Ibuprom", expiresOn: DateTime.utc(2028, 3, 31))),
          ),
          medicineRepositoryProvider.overrideWith(_Registry.new),
        ],
      );
      await tester.pumpAndSettle();
      spotText("Ibuprom").existsAtLeastOnce();
      spotTextWhere((text) => text.contains("2028")).existsAtLeastOnce();
      spotText(t.common.photo.filled(fields: "${t.medicine.sheet.nameLabel}, ${t.medicine.sheet.expiresLabel}"))
          .existsOnce();
      expect(find.textContaining("pudelko.jpg"), findsOneWidget);
    }),
  );

  testWidgets("a photo fills the details a medicine box shows, but not what the register gave", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      MedicineSheet(
        medicine: Medicine(name: "Lantus", kind: MedicineKind.medicine, createdAt: DateTime.utc(2026)),
        photo: fakePhoto("pudelko.jpg"),
        kind: MedicineKind.medicine,
        household: fixtureHouseholdState(),
        onDeleted: (_, _) {},
      ),
      overrides: [
        ...widgetTestOverrides(
          assistant: FakeAssistant(
            () => MedicineBoxReading(
              name: "LANTUS SoloStar",
              substance: "Insulinum glarginum",
              strength: "100 j./ml",
              contents: "5 × 3 ml",
            ),
          ),
        ),
        medicineRepositoryProvider.overrideWith(_Registry.new),
      ],
    );
    await tester.pumpAndSettle();
    spotText("Lantus").existsAtLeastOnce();
    expect(find.text("LANTUS SoloStar"), findsNothing);
    spotText("Insulinum glarginum").existsAtLeastOnce();
    spotText("100 j./ml").existsAtLeastOnce();
    spotText("5 × 3 ml").existsAtLeastOnce();
    expect(_stock(tester), "5");
  });

  testWidgets("a worn supply has the day its piece was put on", (tester) async {
    await pumpApp(
      tester,
      MedicineSheet(
        medicine: Medicine(
          id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
          name: "Sensory",
          kind: MedicineKind.diabetes,
          createdAt: DateTime.utc(2026),
        ),
        kind: MedicineKind.diabetes,
        household: fixtureHouseholdState(),
        onDeleted: (_, _) {},
      ),
      overrides: [...widgetTestOverrides(), medicineRepositoryProvider.overrideWith(_Offline.new)],
    );
    await tester.pump();
    spotText(t.medicine.sheet.inUseSinceLabel).doesNotExist();
    await tester.enterText(
      find.byWidgetPredicate((widget) => widget is AppTextField && widget.label == t.medicine.sheet.wearDaysLabel),
      "14",
    );
    await tester.pump();
    spotText(t.medicine.sheet.inUseSinceLabel).existsOnce();
  });
}
