import "../generated/protocol.dart";
import "tomojdom_token.dart";

// Most responses are a list of nodes; a node is [key, field1, field2, …, [children]]. The first letter of the key
// tells the kind (WmsOsoby: "o…" person, "w…" community).

class DataNode {
  DataNode._(this.key, this.d, this.children);

  factory DataNode.parse(Object? raw) {
    if (raw is! List || raw.length < 2) throw const TomojdomApiException(ApartmentError.unreachable, "node");
    final children = raw.last;
    return DataNode._(
      "${raw.first}",
      raw.sublist(1, raw.length - 1),
      children is List ? [for (final child in children) DataNode.parse(child)] : const [],
    );
  }

  static List<DataNode> list(Object? json) {
    if (json == null) return const [];
    if (json is! List) throw const TomojdomApiException(ApartmentError.unreachable, "node list");
    return [for (final node in json) DataNode.parse(node)];
  }

  final String key;
  final List<Object?> d;
  final List<DataNode> children;

  Object? operator [](int i) => i < d.length ? d[i] : null;
  String? text(int i) => switch (this[i]) {
    final String value when value.trim().isNotEmpty => value.trim(),
    _ => null,
  };
  int? integer(int i) => switch (this[i]) {
    final int value => value,
    final num value => value.toInt(),
    final String value => int.tryParse(value),
    _ => null,
  };

  /// Złoty amount → grosze.
  int grosze(int i) => toGrosze(this[i]);
}

/// A złoty amount (number) → grosze.
int toGrosze(Object? value) => value is num ? (value * 100).round() : 0;

/// A ToMojDom date or date-time ("2026-12-15", "2026-12-15T18:00:00"), in Polish local time as written. The
/// placeholder year 1000 (the web app's MinDt) is the "opening balance" date and comes back as null.
({int year, int month, int day, int hour, int minute})? parseLocal(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r"^(\d{4})(?:-(\d{1,2}))?(?:-(\d{1,2}))?(?:[T ](\d{1,2}):(\d{2}))?").firstMatch(value.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  if (year <= 1000 || year >= 3000) return null;
  return (
    year: year,
    month: int.parse(match[2] ?? "1"),
    day: int.parse(match[3] ?? "1"),
    hour: int.parse(match[4] ?? "0"),
    minute: int.parse(match[5] ?? "0"),
  );
}

/// A day as the app stores days: midnight UTC of that date.
DateTime? parseDay(Object? value) => switch (parseLocal(value)) {
  final d? => DateTime.utc(d.year, d.month, d.day),
  null => null,
};

/// A moment written in Polish time (Europe/Warsaw), in UTC.
DateTime? parseWarsawTime(Object? value) => switch (parseLocal(value)) {
  final d? => warsawToUtc(d.year, d.month, d.day, d.hour, d.minute),
  null => null,
};

/// Polish local time → UTC: CET (UTC+1), CEST (UTC+2) from the last Sunday of March 2:00 to the last Sunday of
/// October 3:00.
DateTime warsawToUtc(int year, int month, int day, int hour, int minute) {
  DateTime lastSunday(int month) {
    final last = DateTime.utc(year, month + 1, 0);
    return DateTime.utc(year, month, last.day - last.weekday % 7);
  }

  final local = DateTime.utc(year, month, day, hour, minute);
  final summerFrom = lastSunday(3).add(const Duration(hours: 2));
  final summerTo = lastSunday(10).add(const Duration(hours: 3));
  final summer = !local.isBefore(summerFrom) && local.isBefore(summerTo);
  return local.subtract(Duration(hours: summer ? 2 : 1));
}
