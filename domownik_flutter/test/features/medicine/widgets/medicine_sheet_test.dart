import "package:domownik/features/medicine/api/medicine_repository.dart";
import "package:domownik/features/medicine/widgets/medicine_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart" hide MedicineRepository;
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _Registry extends MedicineRepository {
  @override
  Future<MedicinePack?> findPack(String gtin) async => gtin == "05909990022991"
      ? MedicinePack(gtin: gtin, name: "Apap", substance: "Paracetamolum", strength: "500 mg", contents: "24 tabl.")
      : null;
}

class _Offline extends MedicineRepository {
  @override
  Future<MedicinePack?> findPack(String gtin) async => throw Exception("offline");
}

Future<void> _pump(WidgetTester tester, MedicineRepository Function() repository, String gtin) async {
  usePhoneSize(tester);
  await pumpApp(
    tester,
    MedicineSheet(
      medicine: null,
      code: (gtin: gtin, expires: DateTime(2027, 12, 31), batch: "AB12"),
      kind: MedicineKind.medicine,
      household: null,
      onDeleted: (_, _) {},
    ),
    overrides: [...widgetTestOverrides(), medicineRepositoryProvider.overrideWith(repository)],
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets("a scanned code fills the medicine from the register", (tester) async {
    await _pump(tester, _Registry.new, "05909990022991");
    spotText(t.medicine.sheet.barcodeFound).existsOnce();
    spotText("Apap").existsAtLeastOnce();
    spotText("Paracetamolum").existsAtLeastOnce();
    spotText("500 mg").existsAtLeastOnce();
    spotText("24 tabl.").existsAtLeastOnce();
    spotTextWhere((text) => text.contains("2027")).existsAtLeastOnce();
  });

  testWidgets("an unknown code keeps the expiry date from the 2D code", (tester) async {
    await _pump(tester, _Registry.new, "05909990099999");
    spotText(t.medicine.sheet.barcodeUnknownExpiry).existsOnce();
    spotTextWhere((text) => text.contains("2027")).existsAtLeastOnce();
  });

  testWidgets("offline: the expiry date stays and the sheet says the register is unreachable", (tester) async {
    await _pump(tester, _Offline.new, "05909990022991");
    spotText(t.medicine.sheet.barcodeOfflineExpiry).existsOnce();
  });

  testWidgets("a photo of the box fills the name and the expiry date and is attached", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      MedicineSheet(
        medicine: null,
        photo: fakePhoto("pudelko.jpg"),
        kind: MedicineKind.medicine,
        household: null,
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
  });
}
