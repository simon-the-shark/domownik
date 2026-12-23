import "package:clock/clock.dart";
import "package:domownik/features/medicine/api/diabetyk24_repository.dart";
import "package:domownik/features/medicine/models/diabetyk24_order.dart";
import "package:domownik/features/medicine/models/diabetyk24_status.dart";
import "package:domownik/features/medicine/models/imported_supply.dart";
import "package:domownik/features/medicine/widgets/diabetyk24_card.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("with an empty cabinet, the order fills it in: new supplies ticked, glucose tablets not", (tester) async {
    final added = <List<SupplySetup>>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 18, 9)), () async {
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: Diabetyk24Card(
            supplies: const [],
            purchases: const IListConst<MedicinePurchase>([]),
            onConnect: () {},
            onRecord: (_) {},
            onRecordAll: (_) async {},
            onAddSupplies: (setups) async => added.add(setups),
          ),
        ),
        overrides: [...widgetTestOverrides(), diabetyk24Provider.overrideWith(_ConnectedDiabetyk24.new)],
      );
      await tester.pump();

      spotText(t.medicine.diabetyk24.setupTitleFirst).existsOnce();
      spotText("Sensor CGM Simplera Sync").existsOnce();
      spotText("Pojemnik na insulinę 3 ml").existsOnce();
      spotText("Zestaw infuzyjny MiniMed Quick-set").existsOnce();
      spotText(
        [
          t.medicine.diabetyk24.draftStock(n: 3),
          t.medicine.diabetyk24.draftWear(n: 7),
          t.medicine.diabetyk24.draftNext(day: "7 stycznia"),
        ].join(t.medicine.diabetyk24.separator),
      ).existsOnce();
      spotText(t.medicine.diabetyk24.notSupply).existsOnce();
      spot<AppButton>().withChild(spotText(t.medicine.diabetyk24.setupAdd(n: 3))).existsOnce();

      // Untick the infusion sets, then add the rest.
      await act.tap(
        spot<AppCheckbox>().whereWidgetProp(
          widgetProp("semanticLabel", (widget) => widget.semanticLabel),
          (label) => label == "Zestaw infuzyjny MiniMed Quick-set",
        ),
      );
      await tester.pump();
      await act.tap(spot<AppButton>().withChild(spotText(t.medicine.diabetyk24.setupAdd(n: 2))));
      await tester.pump(const Duration(seconds: 1));
    });

    expect(added.single.map((s) => s.name), ["Sensor CGM Simplera Sync", "Pojemnik na insulinę 3 ml"]);
    expect(added.single.first.purchases.single.externalRef, "diabetyk24:2002588152:sensor");
  });

  testWidgets("says which supplies the check added by itself", (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 18, 9)), () async {
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: Diabetyk24Card(
            supplies: const [],
            purchases: const IListConst<MedicinePurchase>([]),
            onConnect: () {},
            onRecord: (_) {},
            onRecordAll: (_) async {},
            onAddSupplies: (_) async {},
          ),
        ),
        overrides: [
          ...widgetTestOverrides(),
          diabetyk24Provider.overrideWith(
            () => _ConnectedDiabetyk24(const IListConst(["Sensor CGM Simplera Sync", "Pojemnik na insulinę 3 ml"])),
          ),
        ],
      );
      await tester.pump(const Duration(seconds: 1));

      spotText(t.medicine.diabetyk24.autoAdded(names: "Sensor CGM Simplera Sync, Pojemnik na insulinę 3 ml"))
          .existsOnce();
    });
  });
}

class _ConnectedDiabetyk24 extends Diabetyk24 {
  _ConnectedDiabetyk24([this.added = const IListConst<String>([])]);

  final IList<String> added;

  @override
  Future<Diabetyk24Status> build() async => Diabetyk24Status(
    connected: true,
    orders: <Diabetyk24Order>[
      (
        number: "2002588152",
        placedOn: DateTime(2026, 12, 3),
        status: "Zrealizowane",
        items: const [
          (name: "Sensor CGM Simplera™ Sync 1 szt. - do pompy MiniMed 780G (MMT-5120D2)", slug: "sensor", units: 5),
          (
            name: "Pojemnik na insulinę 3 ml do pomp Medtronic MiniMed™ (MMT-332A) (Refundacja NFZ | Pojemnik)",
            slug: "pojemnik",
            units: 10,
          ),
          (
            name: "Zestaw infuzyjny MiniMed™ Quick-set™ do pomp Medtronic MiniMed™ (Refundacja NFZ | Zestaw)",
            slug: "zestaw",
            units: 10,
          ),
          (name: "Glukoza w tabletkach", slug: "glukoza", units: 1),
        ],
      ),
    ].lock,
    checkedAt: DateTime(2026, 12, 18, 8),
    added: added,
  );

  @override
  Future<void> refresh({bool force = false}) async {}
}
