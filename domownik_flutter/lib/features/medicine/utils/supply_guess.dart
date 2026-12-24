import "../../../config/medicine_config.dart";

/// Kinds of diabetes supplies recognised in shop product names.
enum SupplyType { sensor, transmitter, reservoir, infusionSet, strips, lancets, needles, patches, insulin }

/// What a product most likely is, and how many days one piece lasts when that is fixed by the product (a Simplera
/// sensor: 7, a Libre: 14, a reservoir: 3). Null wear days: it doesn't run on a wear time (strips, insulin).
typedef SupplyGuess = ({SupplyType type, int? wearDays});

/// Guesses the supply type from a product or supply name; null when it doesn't look like a diabetes supply
/// (glucose tablets, a pump case).
SupplyGuess? guessSupply(String name) {
  final text = name.toLowerCase();
  bool has(List<String> words) => words.any(text.contains);
  if (has(_accessories)) return null;
  if (_isPatch(text)) return (type: SupplyType.patches, wearDays: null);
  final extended = has(_extended);
  if (has(_reservoir)) {
    return (
      type: SupplyType.reservoir,
      wearDays: extended ? MedicineConfig.extendedWearDays : MedicineConfig.pumpWearDays,
    );
  }
  if (has(_infusionSet)) {
    return (
      type: SupplyType.infusionSet,
      wearDays: extended ? MedicineConfig.extendedWearDays : MedicineConfig.pumpWearDays,
    );
  }
  if (has(_transmitter)) return (type: SupplyType.transmitter, wearDays: null);
  if (has(_sensor)) {
    final model = MedicineConfig.sensorWearDays.entries.where((entry) => text.contains(entry.key)).firstOrNull;
    return (type: SupplyType.sensor, wearDays: model?.value ?? MedicineConfig.defaultSensorWearDays);
  }
  if (has(_strips)) return (type: SupplyType.strips, wearDays: null);
  if (has(_lancets)) return (type: SupplyType.lancets, wearDays: null);
  if (has(_needles)) return (type: SupplyType.needles, wearDays: null);
  if (has(_insulin)) return (type: SupplyType.insulin, wearDays: null);
  return null;
}

/// Patches are named after what they hold ("Plastry na sensor FreeStyle Libre"), so the word that comes first decides:
/// a sensor sold with a patch stays a sensor.
bool _isPatch(String text) {
  int? first(Iterable<String> words) =>
      words.map(text.indexOf).where((index) => index >= 0).fold<int?>(null, (a, b) => a == null || b < a ? b : a);
  final patch = first(_patches);
  if (patch == null) return false;
  final held = first([..._sensor, ..._transmitter, ..._infusionSet, ..._reservoir]);
  return held == null || patch < held;
}

/// A short supply name from a shop product name: "Sensor CGM Simplera™ Sync 1 szt. - do pompy MiniMed 780G
/// (MMT-5120D2)" → "Sensor CGM Simplera Sync". Falls back to the trimmed product name.
String supplyName(String productName) {
  var name = productName.replaceAll(RegExp("[™®©]"), "");
  name = name.replaceAll(RegExp(r"\([^)]*\)"), " ");
  name = name.split(RegExp(r"\s[-–—|]\s")).first;
  name = name.split(RegExp(r"\sdo\s+pomp", caseSensitive: false)).first;
  name = name.replaceAll(RegExp(r"\b\d+\s*szt\.?", caseSensitive: false), " ");
  name = name.replaceAll(RegExp(r"\s+"), " ").trim();
  name = name.replaceAll(RegExp(r"[\s,.;:\-–|]+$"), "");
  return name.isEmpty ? productName.trim() : name;
}

// Cases, bags and pump belts, even "na insulinę" or "na sensor"; chargers, inserters and patch removers.
const _accessories = [
  "etui",
  "pokrowiec",
  "futerał",
  "saszetk",
  "torb",
  "plecak",
  "chłodz",
  "pasek do pomp",
  "pas do",
  "ładowark",
  "-serter",
  "spray",
  "do usuwania",
];

// Checked in this order: a reservoir is "pojemnik na insulinę", so it goes before insulin, and "transmiter do
// sensora" is a transmitter, so it goes before a sensor.
const _reservoir = ["pojemnik", "zbiornik", "reservoir", "ampułk"];
const _infusionSet = ["infuzyj", "quick-set", "quickset", "kaniul", "wkłuc", "infusion"];
const _transmitter = ["transmiter", "transmitter", "nadajnik"];
const _sensor = ["sensor", "czujnik"];
const _strips = ["paski", "pasek", "strips"];
const _lancets = ["lancet"];
const _needles = ["igły", "igła", "igly", "igla", "needle"];
const _patches = ["plaster", "plastr", "patch"];
const _insulin = [
  "insulin",
  "penfill",
  "novorapid",
  "humalog",
  "fiasp",
  "lyumjev",
  "apidra",
  "tresiba",
  "toujeo",
  "lantus",
  "levemir",
  "abasaglar",
];
const _extended = ["extended"];
