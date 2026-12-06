import "../config/household_config.dart";

/// 6000 → "60/40" (basis points of person A's share).
String formatRatio(int ratioA) {
  final a = (ratioA * 100 / HouseholdConfig.ratioScale).round();
  return "$a/${100 - a}";
}
