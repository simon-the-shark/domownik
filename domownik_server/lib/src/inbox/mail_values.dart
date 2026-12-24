const _amountLabels = [
  "do zapłaty",
  "kwota do zapłaty",
  "pozostało do zapłaty",
  "razem do zapłaty",
  "suma",
  "razem",
  "kwota",
  "wartość zamówienia",
  "łącznie",
  "total",
  "amount due",
];

/// An amount in grosze with its currency, read from labelled lines first ("Do zapłaty: 123,45 zł"), then the largest
/// amount with a currency anywhere in the text.
({int amount, String currency})? readAmount(String text) {
  final plain = text.replaceAll(_thinSpaces, " ");
  final lines = plain.split(RegExp(r"\r?\n"));
  for (final label in _amountLabels) {
    for (var i = 0; i < lines.length; i++) {
      final lower = lines[i].toLowerCase();
      final at = lower.indexOf(label);
      if (at < 0) continue;
      // The value can be on the same line after the label, or on the next one (tables in HTML mails).
      final rest = lines[i].substring(at + label.length);
      if (_partOfTotal.hasMatch(rest)) continue;
      final found = _moneyIn(rest) ?? (i + 1 < lines.length ? _moneyIn(lines[i + 1]) : null);
      if (found != null) return found;
    }
  }
  ({int amount, String currency})? best;
  for (final match in _moneyWithCurrency.allMatches(plain)) {
    final found = _fromMatch(match);
    if (found != null && (best == null || found.amount > best.amount)) best = found;
  }
  return best;
}

/// The spaces invoices put between thousands besides the usual one.
final _thinSpaces = RegExp("[\u00a0\u2007\u2009\u202f]");

/// What follows a label of a net amount or of the tax alone ("Kwota netto", "Suma VAT").
final _partOfTotal = RegExp(r"^\s*(?:netto|vat|podatk|podatek|net\b|tax\b)", caseSensitive: false);

/// The first form is the English one, "1,234.56": read as a Polish one it would end at "1,23".
const _number = r"(\d{1,3}(?:,\d{3})+\.\d{2}(?!\d)|\d{1,3}(?:[  .]\d{3})+(?:[.,]\d{1,2})?|\d+(?:[.,]\d{1,2})?)";
const _currency = r"(zł|zl|pln|eur|€|usd|\$|gbp|£|chf|czk)";
final _moneyWithCurrency = RegExp("$_number\\s*$_currency(?![a-z])", caseSensitive: false);
final _currencyFirst = RegExp("$_currency\\s*$_number", caseSensitive: false);

({int amount, String currency})? _moneyIn(String text) {
  final withCurrency = _moneyWithCurrency.firstMatch(text);
  if (withCurrency != null) return _fromMatch(withCurrency);
  final currencyFirst = _currencyFirst.firstMatch(text);
  if (currencyFirst != null) {
    final amount = parseGrosze(currencyFirst.group(2)!);
    if (amount != null) return (amount: amount, currency: _currencyCode(currencyFirst.group(1)!));
  }
  final bare = RegExp(
    r"^[\s:=]*"
    "$_number"
    r"\s*$",
  ).firstMatch(text);
  if (bare != null) {
    final amount = parseGrosze(bare.group(1)!);
    if (amount != null && bare.group(1)!.contains(RegExp("[.,]"))) return (amount: amount, currency: "PLN");
  }
  return null;
}

({int amount, String currency})? _fromMatch(RegExpMatch match) {
  final amount = parseGrosze(match.group(1)!);
  if (amount == null) return null;
  return (amount: amount, currency: _currencyCode(match.group(2)!));
}

String _currencyCode(String raw) => switch (raw.toLowerCase()) {
  "zł" || "zl" || "pln" => "PLN",
  "eur" || "€" => "EUR",
  "usd" || r"$" => "USD",
  "gbp" || "£" => "GBP",
  final other => other.toUpperCase(),
};

/// "1 234,56", "1.234,56", "1234.56", "99" → grosze; null when it is too much to be an amount (a number of something).
int? parseGrosze(String raw) {
  var value = raw.replaceAll(RegExp("[ \u00a0]"), "");
  final lastSeparator = value.lastIndexOf(RegExp("[.,]"));
  if (lastSeparator >= 0 && value.length - lastSeparator - 1 <= 2) {
    final whole = value.substring(0, lastSeparator).replaceAll(RegExp("[.,]"), "");
    final fraction = value.substring(lastSeparator + 1).padRight(2, "0");
    value = "$whole.$fraction";
  } else {
    value = value.replaceAll(RegExp("[.,]"), "");
  }
  final parsed = double.tryParse(value);
  if (parsed == null || parsed > _maxAmount) return null;
  return (parsed * 100).round();
}

const _maxAmount = 100000000;

/// The first date after one of [labels], on the same line or the next one.
DateTime? labelledDate(String text, List<String> labels) {
  final lines = text.split(RegExp(r"\r?\n"));
  for (final label in labels) {
    for (var i = 0; i < lines.length; i++) {
      final lower = lines[i].toLowerCase();
      final at = lower.indexOf(label);
      if (at < 0) continue;
      final found =
          readDate(lines[i].substring(at + label.length)) ?? (i + 1 < lines.length ? readDate(lines[i + 1]) : null);
      if (found != null) return found;
    }
  }
  return null;
}

/// The end of a period ("od 01.01.2026 do 31.12.2026", "ważna do 31.12.2026").
DateTime? validUntil(String text) {
  final match = RegExp(
    r"(?:do|until|to)\s*[:\-]?\s*("
    "$_datePattern"
    ")",
    caseSensitive: false,
  ).firstMatch(text);
  return match == null ? null : readDate(match.group(1)!);
}

const _months = {
  "stycznia": 1,
  "lutego": 2,
  "marca": 3,
  "kwietnia": 4,
  "maja": 5,
  "czerwca": 6,
  "lipca": 7,
  "sierpnia": 8,
  "września": 9,
  "października": 10,
  "listopada": 11,
  "grudnia": 12,
};

final _datePattern =
    r"\d{4}-\d{1,2}-\d{1,2}|\d{1,2}[./-]\d{1,2}[./-]\d{4}|\d{1,2}\s+(?:"
    "${_months.keys.join("|")}"
    r")\s+\d{4}";

/// The first date in [text]: 2026-12-20, 20.12.2026, 20/12/2026, 20-12-2026 or "20 grudnia 2026".
DateTime? readDate(String text) {
  final match = RegExp(_datePattern, caseSensitive: false).firstMatch(text);
  if (match == null) return null;
  final raw = match.group(0)!.toLowerCase();
  final iso = RegExp(r"^(\d{4})-(\d{1,2})-(\d{1,2})$").firstMatch(raw);
  final numeric = RegExp(r"^(\d{1,2})[./-](\d{1,2})[./-](\d{4})$").firstMatch(raw);
  final words = RegExp(r"^(\d{1,2})\s+(\S+)\s+(\d{4})$").firstMatch(raw);
  final (year, month, day) = switch ((iso, numeric, words)) {
    (final m?, _, _) => (int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!)),
    (_, final m?, _) => (int.parse(m.group(3)!), int.parse(m.group(2)!), int.parse(m.group(1)!)),
    (_, _, final m?) => (int.parse(m.group(3)!), _months[m.group(2)!] ?? 0, int.parse(m.group(1)!)),
    _ => (0, 0, 0),
  };
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime.utc(year, month, day);
  return date.month == month ? date : null;
}
