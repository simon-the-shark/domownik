/// A month as stored on settlements and recurring charges: "2026-12".
String monthKey(DateTime day) => "${day.year}-${day.month.toString().padLeft(2, "0")}";

/// The first day of a [monthKey] (local date).
DateTime monthStart(String key) {
  final [year, month] = key.split("-").map(int.parse).toList();
  return DateTime(year, month);
}

/// The month before or after [key] by [delta].
String shiftMonth(String key, int delta) {
  final start = monthStart(key);
  return monthKey(DateTime(start.year, start.month + delta));
}

/// A [monthKey] from a URL, or null when it is missing or malformed.
String? parseMonthKey(String? value) {
  if (value == null) return null;
  final match = RegExp(r"^(\d{4})-(\d{2})$").firstMatch(value);
  if (match == null) return null;
  final month = int.parse(match.group(2)!);
  return month >= 1 && month <= DateTime.monthsPerYear ? value : null;
}

/// A day as in file names: "2026-12-06".
String dayKey(DateTime day) => "${monthKey(day)}-${day.day.toString().padLeft(2, "0")}";
