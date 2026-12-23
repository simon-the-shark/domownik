import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "dates.dart";
import "google_event_mapping.dart";

/// How often a series repeats, as the app offers it.
enum RepeatFrequency { daily, weekly, monthly, yearly }

/// The RFC 5545 rule of a simple series ("RRULE:FREQ=WEEKLY").
String recurrenceOf(RepeatFrequency frequency) => "RRULE:FREQ=${frequency.name.toUpperCase()}";

/// The simple frequency of [recurrence], or null when there is none or it is more than that.
RepeatFrequency? frequencyOf(String? recurrence) {
  if (recurrence == null) return null;
  final rule = _rule(recurrence);
  if (rule == null || rule.length != 1) return null;
  return RepeatFrequency.values.asNameMap()[rule["FREQ"]?.toLowerCase()];
}

Map<String, String>? _rule(String recurrence) {
  for (final line in recurrence.split("\n")) {
    if (!line.startsWith("RRULE:")) continue;
    return {
      for (final part in line.substring("RRULE:".length).split(";"))
        if (part.split("=") case [final key, final value]) key.toUpperCase(): value,
    };
  }
  return null;
}

DateTime? _ruleDate(String value) {
  final match = RegExp(r"^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z)?)?$").firstMatch(value);
  if (match == null) return null;
  int at(int group) => int.parse(match.group(group) ?? "0");
  return match.group(7) == null
      ? DateTime(at(1), at(2), at(3), at(4), at(5), at(6))
      : DateTime.utc(at(1), at(2), at(3), at(4), at(5), at(6)).toLocal();
}

const _weekdays = {"MO": 1, "TU": 2, "WE": 3, "TH": 4, "FR": 5, "SA": 6, "SU": 7};

/// Local starts of the occurrences of a series beginning at [start], from [from] (inclusive) to [to] (exclusive).
/// Supports FREQ (daily to yearly), INTERVAL, COUNT, UNTIL, BYDAY on weekly rules and EXDATE lines: what Google and
/// the app write for everyday series. Anything else yields just [start].
Iterable<DateTime> occurrenceStarts(String recurrence, DateTime start, DateTime from, DateTime to) sync* {
  final rule = _rule(recurrence);
  final frequency = RepeatFrequency.values.asNameMap()[rule?["FREQ"]?.toLowerCase()];
  if (rule == null || frequency == null) {
    if (!start.isBefore(from) && start.isBefore(to)) yield start;
    return;
  }
  // At least 1: with a 0 the days below would never end.
  final interval = math.max(1, int.tryParse(rule["INTERVAL"] ?? "") ?? 1);
  final count = int.tryParse(rule["COUNT"] ?? "");
  final until = rule["UNTIL"] == null ? null : _ruleDate(rule["UNTIL"]!);
  final excluded = {
    for (final line in recurrence.split("\n"))
      if (line.startsWith("EXDATE"))
        for (final value in line.substring(line.indexOf(":") + 1).split(",")) ?_ruleDate(value.trim()),
  };
  final byDay = [for (final day in (rule["BYDAY"] ?? "").split(",")) ?_weekdays[day.trim()]]..sort();

  DateTime withTime(DateTime day) => DateTime(day.year, day.month, day.day, start.hour, start.minute, start.second);
  Iterable<DateTime> candidates() sync* {
    for (var step = 0; ; step++) {
      switch (frequency) {
        case RepeatFrequency.daily:
          yield withTime(addDays(start, step * interval));
        case RepeatFrequency.weekly when byDay.isNotEmpty:
          final week = addDays(startOfWeek(start), step * interval * DateTime.daysPerWeek);
          for (final weekday in byDay) {
            final day = withTime(addDays(week, weekday - DateTime.monday));
            if (!day.isBefore(start)) yield day;
          }
        case RepeatFrequency.weekly:
          yield withTime(addDays(start, step * interval * DateTime.daysPerWeek));
        case RepeatFrequency.monthly:
          final month = DateTime(start.year, start.month + step * interval);
          if (start.day <= daysInMonth(month)) {
            yield withTime(DateTime(month.year, month.month, start.day));
          }
        case RepeatFrequency.yearly:
          final year = start.year + step * interval;
          if (start.month != DateTime.february || start.day <= daysInMonth(DateTime(year, DateTime.february))) {
            yield withTime(DateTime(year, start.month, start.day));
          }
      }
    }
  }

  var produced = 0;
  for (final candidate in candidates()) {
    if (until != null && candidate.isAfter(until)) return;
    if (!candidate.isBefore(to)) return;
    produced++;
    if (count != null && produced > count) return;
    if (candidate.isBefore(from) || excluded.any((date) => date.isAtSameMomentAs(candidate))) continue;
    yield candidate;
  }
}

/// [events] as they show between [from] and [to]: series unfolded into occurrences (each a copy of the series row
/// with its own start and `originalStartsAt` set to it), changed occurrences in place of the planned ones, cancelled
/// occurrences and rows deleted in the app left out. Other rows pass as they are.
List<CalendarEvent> expandEvents(Iterable<CalendarEvent> events, DateTime from, DateTime to) {
  final all = [
    for (final event in events)
      if (event.deletedAt == null) event,
  ];
  final series = {
    for (final event in all)
      if (event.recurrence != null && event.recurringEventId == null) event.googleEventId ?? googleIdOf(event.id!),
  };
  // A changed day whose series is gone (deleted in the app or in Google) goes with it.
  final visible = [
    for (final event in all)
      if (event.recurringEventId == null || series.contains(event.recurringEventId)) event,
  ];
  final replaced = {
    for (final event in visible)
      if ((event.recurringEventId, event.originalStartsAt) case (final series?, final original?))
        (series, original.toUtc()),
  };
  return [
    for (final event in visible)
      if (event.cancelled)
        ...const <CalendarEvent>[]
      else if (event.recurrence case final recurrence? when event.recurringEventId == null)
        ..._occurrences(event, recurrence, from, to, replaced)
      else
        event,
  ];
}

Iterable<CalendarEvent> _occurrences(
  CalendarEvent series,
  String recurrence,
  DateTime from,
  DateTime to,
  Set<(String, DateTime)> replaced,
) sync* {
  final seriesId = series.googleEventId ?? googleIdOf(series.id!);
  final start = series.allDay ? readDay(series.startsAt) : series.startsAt.toLocal();
  final endsAt = series.endsAt;
  // All-day lengths in calendar days (a DST change inside the event must not move its last day).
  final length = endsAt == null || series.allDay ? null : endsAt.toLocal().difference(start);
  final days = endsAt == null || !series.allDay ? null : endsAt.difference(series.startsAt).inDays;
  for (final occurrence in occurrenceStarts(recurrence, start, from, to)) {
    final stored = series.allDay ? storeDay(occurrence) : occurrence.toUtc();
    if (replaced.contains((seriesId, stored))) continue;
    final end = switch ((length, days)) {
      (final length?, _) => occurrence.add(length).toUtc(),
      (_, final days?) => storeDay(addDays(occurrence, days)),
      _ => null,
    };
    yield series.copyWith(startsAt: stored, endsAt: end, originalStartsAt: stored);
  }
}
