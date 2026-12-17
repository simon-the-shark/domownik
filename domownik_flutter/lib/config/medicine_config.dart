abstract class MedicineConfig {
  /// Coverage presets offered when recording a purchase of a diabetes supply, in months.
  static const coverageMonths = [1, 2, 3];

  /// Days counted per month of coverage (the next purchase date is the purchase day plus this times the months).
  static const daysPerMonth = 30;

  /// Height of the camera view when scanning a medicine box's barcode.
  static const scannerHeight = 280.0;
}
