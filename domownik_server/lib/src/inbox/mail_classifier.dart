import "../core/days.dart";
import "../generated/protocol.dart";
import "mail_values.dart";
import "mail_vocabulary.dart";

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
  final due = labelledDate(text, dueLabels);
  final issued = labelledDate(text, issueLabels) ?? (sentAt == null ? null : utcDay(sentAt));

  final kind = switch (lower) {
    _ when _has(lower, documentWords) && !_has(lower, invoiceWords) => InboxKind.document,
    _ when _has(lower, invoiceWords) => InboxKind.invoice,
    _ when _has(lower, receiptWords) => InboxKind.receipt,
    _ when _has(lower, documentWords) => InboxKind.document,
    _ => InboxKind.unknown,
  };

  final title = vendor?.name ?? (senderName.trim().isNotEmpty ? senderName.trim() : _shortSubject(subject));
  return switch (kind) {
    InboxKind.document => (
      kind: kind,
      title: _shortSubject(subject) ?? title,
      amount: money?.amount,
      currency: money?.currency,
      dueOn: due ?? validUntil(text),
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

bool _has(String lower, List<String> words) => words.any(lower.contains);

KnownVendor? _knownVendor(String haystack) {
  final lower = haystack.toLowerCase();
  for (final MapEntry(:key, :value) in knownVendors.entries) {
    if (RegExp("(^|[^a-z])${RegExp.escape(key)}([^a-z]|\$)").hasMatch(lower)) return value;
  }
  return null;
}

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
