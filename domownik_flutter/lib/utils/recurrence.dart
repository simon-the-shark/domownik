import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "dates.dart";
import "google_event_mapping.dart";

/// How often a series repeats, as the app offers it.
enum RepeatFrequency { daily, weekly, monthly, yearly }

/// The RFC 5545 rule of a simple series ("RRULE:FREQ=WEEKLY").
String recurrenceOf(RepeatFrequency frequency) => "RRULE:FREQ=${frequency.name.toUpperCase()}";

/// The simple frequency of [recurrence], or null when there is none or it is more than that. Every week on one weekday
/// is how Google writes a plain weekly series.
RepeatFrequency? frequencyOf(String? recurrence) {
  if (recurrence == null) return null;
  final rule = _rule(recurrence);
  if (rule == null) return null;
  final frequency = RepeatFrequency.values.asNameMap()[rule["FREQ"]?.toLowerCase()];
  final parts = {...rule.keys}..removeAll(const {"FREQ", "WKST"});
  if (frequency == RepeatFrequency.weekly && _weekdays.containsKey(rule["BYDAY"])) parts.remove("BYDAY");
  return parts.isEmpty ? frequency : null;
}

/// [recurrence] of a series whose days all moved by [days]: the weekdays a weekly rule names move along.
String shiftWeekdays(String recurrence, int days) {
  final rule = _rule(recurrence);
  final byDay = rule?["BYDAY"];
  if (byDay == null || rule?["FREQ"] != "WEEKLY") return recurrence;
  final names = _weekdays.keys.toList();
  final moved = [
    for (final day in byDay.split(","))
      if (names.indexOf(day.trim()) case final index when index >= 0) names[(index + days) % names.length] else day,
  ];
  return recurrence.replaceFirst("BYDAY=$byDay", "BYDAY=${moved.join(",")}");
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

/// A weekday of a BYDAY list; `nth` is which one in the month ("2MO"), from its end when negative ("-1FR"), or null
/// for every one.
typedef _ByDay = ({int? nth, int weekday});

_ByDay? _byDay(String value) {
  final match = RegExp(r"^([+-]?\d+)?(MO|TU|WE|TH|FR|SA|SU)$").firstMatch(value.trim());
  if (match == null) return null;
  final nth = match.group(1);
  return (nth: nth == null ? null : int.parse(nth), weekday: _weekdays[match.group(2)]!);
}

/// The parts [occurrenceStarts] understands for each frequency; a rule with another one would show on wrong days.
const _supportedParts = {
  RepeatFrequency.daily: <String>{},
  RepeatFrequency.weekly: {"BYDAY"},
  RepeatFrequency.monthly: {"BYDAY", "BYMONTHDAY", "BYSETPOS"},
  RepeatFrequency.yearly: {"BYDAY", "BYMONTHDAY", "BYSETPOS", "BYMONTH"},
};

/// The days of [month] a monthly or yearly rule picks, in order: [byDay] and [byMonthDay] (both when both are given),
/// or [day] when there is neither; of those only the ones at [positions], when given.
List<int> _daysOfMonth(
  DateTime month, {
  required int day,
  required List<_ByDay> byDay,
  required List<int> byMonthDay,
  required List<int> positions,
}) {
  final length = daysInMonth(month);
  bool matches(int candidate) {
    if (byDay.isEmpty && byMonthDay.isEmpty) return candidate == day;
    final weekday = DateTime(month.year, month.month, candidate).weekday;
    final fromStart = (candidate - 1) ~/ DateTime.daysPerWeek + 1;
    final fromEnd = -((length - candidate) ~/ DateTime.daysPerWeek + 1);
    return (byMonthDay.isEmpty || byMonthDay.contains(candidate) || byMonthDay.contains(candidate - length - 1)) &&
        (byDay.isEmpty ||
            byDay.any((d) => d.weekday == weekday && (d.nth == null || d.nth == fromStart || d.nth == fromEnd)));
  }

  final days = [
    for (var candidate = 1; candidate <= length; candidate++)
      if (matches(candidate)) candidate,
  ];
  if (positions.isEmpty) return days;
  return [
    for (final (index, candidate) in days.indexed)
      if (positions.contains(index + 1) || positions.contains(index - days.length)) candidate,
  ];
}

/// Local starts of the occurrences of a series beginning at [start], from [from] (inclusive) to [to] (exclusive).
/// Supports FREQ (daily to yearly), INTERVAL, COUNT, UNTIL, EXDATE lines, weekdays on weekly rules, and days of the
/// month ("the second Monday", "the last day") on monthly and yearly ones: what Google and the app write for everyday
/// series. Anything else yields just [start].
Iterable<DateTime> occurrenceStarts(String recurrence, DateTime start, DateTime from, DateTime to) sync* {
  final rule = _rule(recurrence);
  final frequency = RepeatFrequency.values.asNameMap()[rule?["FREQ"]?.toLowerCase()];
  final byDay = [for (final day in (rule?["BYDAY"] ?? "").split(",")) ?_byDay(day)];
  final supported =
      rule != null &&
      frequency != null &&
      rule.keys.every((part) => !part.startsWith("BY") || _supportedParts[frequency]!.contains(part)) &&
      // Numbered weekdays count within the week, month or year; only the month is understood.
      !(frequency == RepeatFrequency.weekly && byDay.any((day) => day.nth != null)) &&
      !(frequency == RepeatFrequency.yearly && byDay.isNotEmpty && !rule.containsKey("BYMONTH"));
  if (!supported) {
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
  List<int> numbers(String part) => [for (final value in (rule[part] ?? "").split(",")) ?int.tryParse(value.trim())];
  final byMonthDay = numbers("BYMONTHDAY");
  final positions = numbers("BYSETPOS");
  final months = rule.containsKey("BYMONTH") ? (numbers("BYMONTH")..sort()) : [start.month];
  final weekdays = [for (final day in byDay) day.weekday]..sort();

  DateTime withTime(DateTime day) => DateTime(day.year, day.month, day.day, start.hour, start.minute, start.second);
  Iterable<DateTime> inMonth(DateTime month) sync* {
    final days = _daysOfMonth(month, day: start.day, byDay: byDay, byMonthDay: byMonthDay, positions: positions);
    for (final day in days) {
      final at = withTime(DateTime(month.year, month.month, day));
      if (!at.isBefore(start)) yield at;
    }
  }

  Iterable<DateTime> candidates() sync* {
    for (var step = 0; ; step++) {
      switch (frequency) {
        case RepeatFrequency.daily:
          yield withTime(addDays(start, step * interval));
        case RepeatFrequency.weekly when weekdays.isNotEmpty:
          final week = addDays(startOfWeek(start), step * interval * DateTime.daysPerWeek);
          for (final weekday in weekdays) {
            final day = withTime(addDays(week, weekday - DateTime.monday));
            if (!day.isBefore(start)) yield day;
          }
        case RepeatFrequency.weekly:
          yield withTime(addDays(start, step * interval * DateTime.daysPerWeek));
        case RepeatFrequency.monthly:
          final month = DateTime(start.year, start.month + step * interval);
          // Some months have no such day; a rule may have none at all.
          if (!month.isBefore(to)) return;
          yield* inMonth(month);
        case RepeatFrequency.yearly:
          final year = start.year + step * interval;
          if (!DateTime(year).isBefore(to)) return;
          for (final month in months) {
            yield* inMonth(DateTime(year, month));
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

/// The series among some events, to find the one a changed or skipped day belongs to. An event two people are invited
/// to has the same Google id in the calendars of both, so the id alone doesn't tell.
class SeriesIndex {
  SeriesIndex(Iterable<CalendarEvent> events) {
    for (final event in events) {
      if (event.recurrence == null || event.recurringEventId != null) continue;
      _byGoogleId.putIfAbsent(event.googleEventId ?? googleIdOf(event.id!), () => []).add(event);
    }
  }

  final _byGoogleId = <String, List<CalendarEvent>>{};

  /// The series of [day], null when it is not a day of one or the series is gone. One given to "Dom" or taken from it
  /// may still have days of its person before; two people's series are never one another's.
  CalendarEvent? of(CalendarEvent day) {
    final series = _byGoogleId[day.recurringEventId] ?? const [];
    return series.where((event) => event.memberId == day.memberId).firstOrNull ??
        series.where((event) => event.memberId == null || day.memberId == null).firstOrNull;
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
  final index = SeriesIndex(all);
  // One row for each changed day: two phones can each have made one (from Google and from our own sync).
  final changed = <(UuidValue, DateTime), CalendarEvent>{};
  final shown = <CalendarEvent>[];
  for (final event in all) {
    if (event.recurringEventId == null) {
      shown.add(event);
      continue;
    }
    // A changed day whose series is gone (deleted in the app or in Google) goes with it.
    final series = index.of(event);
    if (series == null) continue;
    final original = event.originalStartsAt;
    if (original == null) {
      shown.add(event);
      continue;
    }
    final key = (series.id!, original.toUtc());
    final other = changed[key];
    if (other == null || _editedAt(event).isAfter(_editedAt(other))) changed[key] = event;
  }
  final replaced = changed.keys.toSet();
  return [
    for (final event in [...shown, ...changed.values])
      if (event.cancelled)
        ...const <CalendarEvent>[]
      else if (event.recurrence case final recurrence? when event.recurringEventId == null)
        ..._occurrences(event, recurrence, from, to, replaced)
      else
        event,
  ];
}

DateTime _editedAt(CalendarEvent event) => event.updatedAt ?? event.createdAt;

Iterable<CalendarEvent> _occurrences(
  CalendarEvent series,
  String recurrence,
  DateTime from,
  DateTime to,
  Set<(UuidValue, DateTime)> replaced,
) sync* {
  final start = series.allDay ? readDay(series.startsAt) : series.startsAt.toLocal();
  final endsAt = series.endsAt;
  // All-day lengths in calendar days (a DST change inside the event must not move its last day).
  final length = endsAt == null || series.allDay ? null : endsAt.toLocal().difference(start);
  final days = endsAt == null || !series.allDay ? null : endsAt.difference(series.startsAt).inDays;
  for (final occurrence in occurrenceStarts(recurrence, start, from, to)) {
    final stored = series.allDay ? storeDay(occurrence) : occurrence.toUtc();
    if (replaced.contains((series.id!, stored))) continue;
    final end = switch ((length, days)) {
      (final length?, _) => occurrence.add(length).toUtc(),
      (_, final days?) => storeDay(addDays(occurrence, days)),
      _ => null,
    };
    yield series.copyWith(startsAt: stored, endsAt: end, originalStartsAt: stored);
  }
}
