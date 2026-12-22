/// [moment]'s day the way the app stores days: midnight UTC of that date.
DateTime utcDay(DateTime moment) => DateTime.utc(moment.year, moment.month, moment.day);

/// [day] as "2026-12-20".
String dayKey(DateTime day) =>
    "${day.year.toString().padLeft(4, "0")}-${day.month.toString().padLeft(2, "0")}-"
    "${day.day.toString().padLeft(2, "0")}";
