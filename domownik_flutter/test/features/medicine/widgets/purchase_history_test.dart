import "package:domownik/features/medicine/api/medicine_purchases_provider.dart";
import "package:domownik/features/medicine/api/medicine_usages_provider.dart";
import "package:domownik/features/medicine/widgets/purchase_history.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the uses next to the purchases", (tester) async {
    usePhoneSize(tester);
    final id = UuidValue.fromString("01900000-0000-7000-8000-0000000000c1");
    final deletedPurchases = <MedicinePurchase>[];
    final deletedUsages = <MedicineUsage>[];
    await pumpApp(
      tester,
      PurchaseHistory(onDeletePurchase: deletedPurchases.add, onDeleteUsage: deletedUsages.add),
      overrides: [
        ...widgetTestOverrides(),
        medicinesProvider.overrideWith(
          (ref) => Stream.value(
            [Medicine(id: id, name: "Sensory", kind: MedicineKind.diabetes, createdAt: DateTime.utc(2026))].lock,
          ),
        ),
        medicinePurchasesProvider.overrideWith(
          (ref) => Stream.value(
            [MedicinePurchase(medicineId: id, purchasedOn: DateTime.utc(2026, 12, 3), units: 6, coverageDays: 30)].lock,
          ),
        ),
        medicineUsagesProvider.overrideWith(
          (ref) => Stream.value([MedicineUsage(medicineId: id, usedOn: DateTime.utc(2026, 12, 6))].lock),
        ),
      ],
    );
    await tester.pumpAndSettle();
    spotText("Sensory").existsExactlyNTimes(2);
    spotText(t.medicine.history.used).existsOnce();
    spotText("${t.medicine.history.units(n: 6)} · ${t.medicine.history.coverage(n: 30)}").existsOnce();

    // Newest first: the use, then the purchase.
    await tester.tap(find.byType(AppIconButton).first);
    expect((deletedUsages.length, deletedPurchases.length), (1, 0));
    await tester.tap(find.byType(AppIconButton).last);
    expect(deletedPurchases.single.units, 6);
  });
}
