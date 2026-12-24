import "package:domownik/features/medicine/utils/supply_guess.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("shortens Diabetyk24 product names", () {
    expect(
      supplyName("Sensor CGM Simplera™ Sync 1 szt. - do pompy MiniMed 780G (MMT-5120D2)"),
      "Sensor CGM Simplera Sync",
    );
    expect(
      supplyName(
        "Pojemnik na insulinę 3 ml do pomp Medtronic MiniMed™ (MMT-332A) (Refundacja NFZ | Pojemnik na insulinę 3 ml "
        "do pomp Medtronic MiniMed™)",
      ),
      "Pojemnik na insulinę 3 ml",
    );
    expect(
      supplyName(
        "Zestaw infuzyjny MiniMed™ Quick-set™ do pomp Medtronic MiniMed™ (Refundacja NFZ | Zestaw infuzyjny MiniMed™ "
        "Quick-set™ do pomp Medtronic MiniMed™)",
      ),
      "Zestaw infuzyjny MiniMed Quick-set",
    );
    expect(supplyName("Glukoza w tabletkach"), "Glukoza w tabletkach");
  });

  test("recognises the kind and the wear time", () {
    expect(guessSupply("Sensor CGM Simplera Sync 1 szt."), (type: SupplyType.sensor, wearDays: 7));
    expect(guessSupply("FreeStyle Libre 2 Plus sensor"), (type: SupplyType.sensor, wearDays: 14));
    expect(guessSupply("Dexcom G7 sensor"), (type: SupplyType.sensor, wearDays: 10));
    expect(guessSupply("Pojemnik na insulinę 3 ml"), (type: SupplyType.reservoir, wearDays: 3));
    expect(guessSupply("Zestaw infuzyjny MiniMed Quick-set"), (type: SupplyType.infusionSet, wearDays: 3));
    expect(guessSupply("Zestaw infuzyjny MiniMed Extended"), (type: SupplyType.infusionSet, wearDays: 7));
    expect(guessSupply("Transmiter Guardian 4"), (type: SupplyType.transmitter, wearDays: null));
    expect(guessSupply("Paski testowe Contour Plus"), (type: SupplyType.strips, wearDays: null));
    expect(guessSupply("Igły do penów 4 mm"), (type: SupplyType.needles, wearDays: null));
    expect(guessSupply("NovoRapid Penfill"), (type: SupplyType.insulin, wearDays: null));
    expect(guessSupply("Glukoza w tabletkach"), isNull);
  });

  test("cases, bags and pump belts are not supplies, whatever they hold", () {
    for (final name in [
      "Etui na insulinę Frio",
      "Pokrowiec na pompę insulinową",
      "Torba chłodząca na insulinę",
      "Pasek do pompy insulinowej",
      "Saszetka na sensor",
    ]) {
      expect(guessSupply(name), isNull, reason: name);
    }
  });

  test("patches named after the sensor they hold are patches, a sensor sold with one is a sensor", () {
    for (final name in [
      "Plastry ochronne na sensory Medtronic Guardian - 10 szt. kolor czarny",
      "Plastry ochronne na sensor FreeStyle Libre 2 - 10 szt.",
      "Plastry na sensor CGM CureTape - 25 szt., beżowe",
      "3M™ Tegaderm™ plaster do mocowania wkłuć przezroczysty",
    ]) {
      expect(guessSupply(name), (type: SupplyType.patches, wearDays: null), reason: name);
    }
    expect(guessSupply("Sensor Dexcom G7 z plastrem"), (type: SupplyType.sensor, wearDays: 10));
  });

  test("chargers, inserters and patch removers are not supplies", () {
    for (final name in [
      "Uniwersalna ładowarka do transmiterów Medtronic (MMT-7715)",
      "Medtronic Sil-serter® do zestawów infuzyjnych Silhouette",
      "AKUTOL spray do usuwania plastrów 35 ml",
    ]) {
      expect(guessSupply(name), isNull, reason: name);
    }
  });
}
