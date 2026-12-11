import "package:domownik_client/domownik_client.dart";

/// One month of the ledger: its lines in the order ToMojDom lists them and their sum (household's side).
typedef LedgerMonth = ({DateTime month, List<ApartmentEntry> lines, int total});

/// The ledger lines of [year], grouped by month, the newest month first. The current charge is not a ledger line.
List<LedgerMonth> ledgerMonths(Iterable<ApartmentEntry> entries, int year) {
  final byMonth = <DateTime, List<ApartmentEntry>>{};
  for (final entry in entries.toList()..sort(_byKey)) {
    if (entry.kind == ApartmentEntryKind.currentCharge || entry.month.year != year) continue;
    byMonth.putIfAbsent(DateTime.utc(entry.month.year, entry.month.month), () => []).add(entry);
  }
  final months = [
    for (final MapEntry(key: month, value: lines) in byMonth.entries)
      (
        month: month,
        lines: _stableSorted(lines, (a, b) => _order(a).compareTo(_order(b))),
        total: lines.fold(0, (sum, line) => sum + line.amount),
      ),
  ];
  return months..sort((a, b) => b.month.compareTo(a.month));
}

/// Years the ledger has lines for, the newest first.
List<int> ledgerYears(Iterable<ApartmentEntry> entries) => {
  for (final entry in entries)
    if (entry.kind != ApartmentEntryKind.currentCharge) entry.month.year,
}.toList()..sort((a, b) => b.compareTo(a));

/// The parts of the charge in force and its monthly total (positive grosze).
({DateTime? since, List<ApartmentEntry> parts, int total}) currentCharge(Iterable<ApartmentEntry> entries) {
  final parts = [
    for (final entry in entries)
      if (entry.kind == ApartmentEntryKind.currentCharge) entry,
  ]..sort(_byKey);
  return (since: parts.firstOrNull?.month, parts: parts, total: -parts.fold(0, (sum, part) => sum + part.amount));
}

/// The household's balance over every account (positive = overpaid, negative = arrears).
int totalBalance(Iterable<ApartmentBalance> balances) => balances.fold(0, (sum, b) => sum + b.balance);

int _order(ApartmentEntry entry) => switch (entry.kind) {
  ApartmentEntryKind.opening => 0,
  ApartmentEntryKind.charge => 1,
  ApartmentEntryKind.interest => 2,
  ApartmentEntryKind.other => 3,
  ApartmentEntryKind.payment => 4,
  ApartmentEntryKind.settlement => 5,
  ApartmentEntryKind.currentCharge => 6,
};

/// Keys end with the line's position ("2026-11|charge|10"): compare that number, not the text.
int _byKey(ApartmentEntry a, ApartmentEntry b) {
  final (prefixA, numberA) = _split(a.key);
  final (prefixB, numberB) = _split(b.key);
  final byPrefix = prefixA.compareTo(prefixB);
  return byPrefix != 0 ? byPrefix : numberA.compareTo(numberB);
}

(String, int) _split(String key) {
  final at = key.lastIndexOf("|");
  final number = at < 0 ? null : int.tryParse(key.substring(at + 1));
  return number == null ? (key, 0) : (key.substring(0, at), number);
}

/// [items] sorted by [compare], equal ones keeping their order.
List<T> _stableSorted<T>(List<T> items, int Function(T a, T b) compare) {
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final byValue = compare(a.$2, b.$2);
      return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in indexed) item];
}
