abstract class MedicineConfig {
  /// Coverage presets offered when recording a purchase of a diabetes supply, in months.
  static const coverageMonths = [1, 2, 3];

  /// Days counted per month of coverage (the next purchase date is the purchase day plus this times the months).
  static const daysPerMonth = 30;

  /// Wear time of a pump's reservoir and infusion set, in days (changed every 2–3 days, counted as 3).
  static const pumpWearDays = 3;

  /// Extended reservoirs and infusion sets (MiniMed Extended) last a week.
  static const extendedWearDays = 7;

  /// CGM sensor wear time by model name (lower case), in days.
  static const sensorWearDays = {"simplera": 7, "guardian": 7, "dexcom": 10, "libre": 14};

  /// A sensor of a model not in [sensorWearDays].
  static const defaultSensorWearDays = 14;

  /// Below this share of the last purchase a supply's bar turns to the warning colour.
  static const lowSupply = 0.2;

  /// Height of the camera view when scanning a medicine box's barcode.
  static const scannerHeight = 280.0;
}
