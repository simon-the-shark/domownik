import "../generated/protocol.dart";

/// What the household e-mail reads out of one message. Every field is a proposal: the app shows it in
/// "Do przejrzenia" and saves nothing until someone approves it.
typedef InboxProposal = ({
  InboxKind kind,
  String? title,
  int? amount,
  String? currency,
  DateTime? dueOn,
  DateTime? issuedOn,
  ExpenseCategory? category,
  DeadlineType? deadlineType,
});

/// Classifies an e-mail from its sender, subject, text and attachment names. Polish first, English as a fallback.
InboxProposal classifyMail({
  required String senderName,
  required String senderAddress,
  required String subject,
  required String text,
  required List<String> fileNames,
  DateTime? sentAt,
}) {
  final all = "$subject\n$text\n${fileNames.join("\n")}";
  final lower = all.toLowerCase();
  final vendor = _knownVendor("$senderAddress $senderName $lower");
  final money = readAmount(text.isEmpty ? subject : "$subject\n$text");
  final due = _labelledDate(text, _dueLabels);
  final issued = _labelledDate(text, _issueLabels) ?? _dayOf(sentAt);

  final kind = switch (lower) {
    _ when _has(lower, _documentWords) && !_has(lower, _invoiceWords) => InboxKind.document,
    _ when _has(lower, _invoiceWords) => InboxKind.invoice,
    _ when _has(lower, _receiptWords) => InboxKind.receipt,
    _ when _has(lower, _documentWords) => InboxKind.document,
    _ => InboxKind.unknown,
  };

  final title = vendor?.name ?? (senderName.trim().isNotEmpty ? senderName.trim() : _shortSubject(subject));
  return switch (kind) {
    InboxKind.document => (
      kind: kind,
      title: _shortSubject(subject) ?? title,
      amount: money?.amount,
      currency: money?.currency,
      dueOn: due ?? _validUntil(text),
      issuedOn: issued,
      category: null,
      deadlineType: _deadlineType(lower) ?? DeadlineType.other,
    ),
    InboxKind.invoice => (
      kind: kind,
      title: title,
      amount: money?.amount,
      currency: money?.currency,
      dueOn: due,
      issuedOn: issued,
      category: vendor?.category ?? _category(lower) ?? ExpenseCategory.bills,
      deadlineType: due == null ? null : DeadlineType.invoice,
    ),
    InboxKind.receipt => (
      kind: kind,
      title: title,
      amount: money?.amount,
      currency: money?.currency,
      dueOn: null,
      issuedOn: issued,
      category: vendor?.category ?? _category(lower) ?? ExpenseCategory.other,
      deadlineType: null,
    ),
    InboxKind.unknown => (
      kind: kind,
      title: title,
      amount: money?.amount,
      currency: money?.currency,
      dueOn: due,
      issuedOn: issued,
      category: null,
      deadlineType: null,
    ),
  };
}

const _invoiceWords = [
  "faktura",
  "fakturę",
  "faktury",
  "rachunek za",
  "do zapłaty",
  "termin płatności",
  "invoice",
  "amount due",
  "nota obciążeniowa",
  "prognoza",
];
const _receiptWords = [
  "paragon",
  "e-paragon",
  "potwierdzenie zamówienia",
  "potwierdzenie zakupu",
  "twoje zamówienie",
  "zamówienie nr",
  "dziękujemy za zakup",
  "dziękujemy za zamówienie",
  "receipt",
  "order confirmation",
];
const _documentWords = [
  "polisa",
  "polisę",
  "polisy",
  "umowa",
  "umowę",
  "umowy",
  "aneks",
  "ubezpieczenie",
  "ubezpieczenia",
  "certyfikat",
  "gwarancja",
  "karta gwarancyjna",
  "policy",
  "contract",
];

const _dueLabels = [
  "termin płatności",
  "termin zapłaty",
  "płatne do",
  "płatność do",
  "zapłać do",
  "należy zapłacić do",
  "do dnia",
  "due date",
  "payment due",
];
const _issueLabels = ["data wystawienia", "wystawiono", "data zakupu", "data sprzedaży", "issue date", "invoice date"];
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

bool _has(String lower, List<String> words) => words.any(lower.contains);

typedef _Vendor = ({String name, ExpenseCategory category});

/// Suppliers whose invoices and receipts commonly arrive by e-mail.
const _vendors = <String, _Vendor>{
  "pge": (name: "PGE", category: ExpenseCategory.bills),
  "tauron": (name: "Tauron", category: ExpenseCategory.bills),
  "enea": (name: "Enea", category: ExpenseCategory.bills),
  "energa": (name: "Energa", category: ExpenseCategory.bills),
  "e.on": (name: "E.ON", category: ExpenseCategory.bills),
  "pgnig": (name: "PGNiG", category: ExpenseCategory.bills),
  "fortum": (name: "Fortum", category: ExpenseCategory.bills),
  "veolia": (name: "Veolia", category: ExpenseCategory.bills),
  "orange": (name: "Orange", category: ExpenseCategory.bills),
  "t-mobile": (name: "T-Mobile", category: ExpenseCategory.bills),
  "plus.pl": (name: "Plus", category: ExpenseCategory.bills),
  "play.pl": (name: "Play", category: ExpenseCategory.bills),
  "upc": (name: "UPC", category: ExpenseCategory.bills),
  "vectra": (name: "Vectra", category: ExpenseCategory.bills),
  "netia": (name: "Netia", category: ExpenseCategory.bills),
  "inea": (name: "Inea", category: ExpenseCategory.bills),
  "netflix": (name: "Netflix", category: ExpenseCategory.entertainment),
  "spotify": (name: "Spotify", category: ExpenseCategory.entertainment),
  "allegro": (name: "Allegro", category: ExpenseCategory.home),
  "amazon": (name: "Amazon", category: ExpenseCategory.home),
  "ikea": (name: "IKEA", category: ExpenseCategory.home),
  "biedronka": (name: "Biedronka", category: ExpenseCategory.groceries),
  "lidl": (name: "Lidl", category: ExpenseCategory.groceries),
  "carrefour": (name: "Carrefour", category: ExpenseCategory.groceries),
  "auchan": (name: "Auchan", category: ExpenseCategory.groceries),
  "frisco": (name: "Frisco", category: ExpenseCategory.groceries),
  "rossmann": (name: "Rossmann", category: ExpenseCategory.cosmetics),
  "hebe": (name: "Hebe", category: ExpenseCategory.cosmetics),
  "zalando": (name: "Zalando", category: ExpenseCategory.clothes),
  "pyszne": (name: "Pyszne.pl", category: ExpenseCategory.eatingOut),
  "glovo": (name: "Glovo", category: ExpenseCategory.eatingOut),
  "uber": (name: "Uber", category: ExpenseCategory.transport),
  "bolt": (name: "Bolt", category: ExpenseCategory.transport),
  "pkp": (name: "PKP Intercity", category: ExpenseCategory.transport),
  "orlen": (name: "Orlen", category: ExpenseCategory.transport),
};

_Vendor? _knownVendor(String haystack) {
  final lower = haystack.toLowerCase();
  for (final MapEntry(:key, :value) in _vendors.entries) {
    if (RegExp("(^|[^a-z])${RegExp.escape(key)}([^a-z]|\$)").hasMatch(lower)) return value;
  }
  return null;
}

/// A known supplier's name and category in free text (a bank transfer's counterparty and title).
({String name, ExpenseCategory category})? knownVendor(String text) => _knownVendor(text);

/// The category [text] suggests: a known supplier's, or one read from words like "prąd" or "apteka".
ExpenseCategory? categoryHint(String text) => _knownVendor(text)?.category ?? _category(text.toLowerCase());

ExpenseCategory? _category(String lower) => switch (lower) {
  _ when _has(lower, ["prąd", "energi", "gaz ", "paliwa gazowego", "woda", "wody", "ścieki", "czynsz", "wspólnota"]) =>
    ExpenseCategory.bills,
  _ when _has(lower, ["internet", "telefon", "abonament"]) => ExpenseCategory.bills,
  _ when _has(lower, ["apteka", "leki", "przychodnia"]) => ExpenseCategory.health,
  _ when _has(lower, ["bilet", "paliwo", "przejazd"]) => ExpenseCategory.transport,
  _ => null,
};

DeadlineType? _deadlineType(String lower) => switch (lower) {
  _ when _has(lower, [" oc ", "oc/ac", " ac ", "komunikacyjn", "pojazdu", "samochodu"]) => DeadlineType.carInsurance,
  _ when _has(lower, ["przegląd techniczny", "badanie techniczne"]) => DeadlineType.carInspection,
  _ when _has(lower, ["umowa najmu", "najmu"]) => DeadlineType.lease,
  _ when _has(lower, ["internet", "telefon", "światłowód"]) => DeadlineType.internetPhone,
  _ when _has(lower, ["gwarancj"]) => DeadlineType.warranty,
  _ when _has(lower, ["abonament", "subskrypcj", "subscription"]) => DeadlineType.subscription,
  _ when _has(lower, ["badanie", "badania", "wizyta"]) => DeadlineType.medicalCheck,
  _ => null,
};

String? _shortSubject(String subject) {
  final cleaned = subject.replaceAll(RegExp(r"^\s*((re|fw|fwd|odp|pd)\s*:\s*)+", caseSensitive: false), "").trim();
  if (cleaned.isEmpty) return null;
  return cleaned.length > 80 ? "${cleaned.substring(0, 79)}…" : cleaned;
}

DateTime? _dayOf(DateTime? moment) => moment == null ? null : DateTime.utc(moment.year, moment.month, moment.day);

/// An amount in grosze with its currency, read from labelled lines first ("Do zapłaty: 123,45 zł"), then the largest
/// amount with a currency anywhere in the text.
({int amount, String currency})? readAmount(String text) {
  final lines = text.split(RegExp(r"\r?\n"));
  for (final label in _amountLabels) {
    for (var i = 0; i < lines.length; i++) {
      final lower = lines[i].toLowerCase();
      final at = lower.indexOf(label);
      if (at < 0) continue;
      // The value can be on the same line after the label, or on the next one (tables in HTML mails).
      final rest = lines[i].substring(at + label.length);
      final found = _moneyIn(rest) ?? (i + 1 < lines.length ? _moneyIn(lines[i + 1]) : null);
      if (found != null) return found;
    }
  }
  ({int amount, String currency})? best;
  for (final match in _moneyWithCurrency.allMatches(text)) {
    final found = _fromMatch(match);
    if (found != null && (best == null || found.amount > best.amount)) best = found;
  }
  return best;
}

const _number = r"(\d{1,3}(?:[  .]\d{3})+(?:[.,]\d{1,2})?|\d+(?:[.,]\d{1,2})?)";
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

/// "1 234,56", "1.234,56", "1234.56", "99" → grosze.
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
  if (parsed == null) return null;
  return (parsed * 100).round();
}

DateTime? _labelledDate(String text, List<String> labels) {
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
DateTime? _validUntil(String text) {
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
