import "../../../utils/dates.dart";

/// The days the month view of [day]'s month shows: whole weeks, Monday to Sunday, from the week of the 1st to the
/// week of the last day (four to six weeks).
List<DateTime> monthGridDays(DateTime day) {
  final first = startOfWeek(startOfMonth(day));
  final last = DateTime(day.year, day.month + 1, 0);
  final weeks =
      DateTime.utc(
            last.year,
            last.month,
            last.day,
          ).difference(DateTime.utc(first.year, first.month, first.day)).inDays ~/
          DateTime.daysPerWeek +
      1;
  return [for (var index = 0; index < weeks * DateTime.daysPerWeek; index++) addDays(first, index)];
}
