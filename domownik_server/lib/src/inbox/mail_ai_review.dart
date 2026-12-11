import "dart:async";

import "../generated/protocol.dart";
import "mail_ai.dart";
import "mail_classifier.dart";
import "mail_reader.dart";

/// Largest total size of attachments sent to the model with one message (the API takes about 20 MB inline).
const maxAiFileBytes = 12 * 1024 * 1024;

/// Longest message text sent to the model.
const maxAiTextLength = 12000;

const _instruction =
    "You read e-mails that a household forwards to its shared inbox: invoices, receipts and documents such as "
    "insurance policies, contracts or warranties. Most are in Polish. Read the message and its attachments and "
    "fill the fields. A rule-based reader already proposed values; keep them when they are right and correct them "
    "when they are wrong. Use null when the message doesn't say. Never invent amounts or dates.";

/// The response schema (Gemini's OpenAPI subset).
final Map<String, Object?> mailSchema = {
  "type": "OBJECT",
  "properties": {
    "kind": _enum(
      InboxKind.values.map((value) => value.name),
      "invoice: a bill to pay; receipt: already paid; "
      "document: a policy, contract, warranty or other paper with an end date; unknown: anything else",
    ),
    "title": {
      "type": "STRING",
      "nullable": true,
      "description": "Short name: the supplier or store (e.g. PGE, Rossmann) or the document (e.g. OC Toyota)",
    },
    "amount": {
      "type": "NUMBER",
      "nullable": true,
      "description": "Amount to pay or paid, in currency units (e.g. 1234.56)",
    },
    "currency": {"type": "STRING", "nullable": true, "description": "ISO 4217 code, e.g. PLN"},
    "dueOn": {
      "type": "STRING",
      "nullable": true,
      "description": "Payment deadline, or the end of the policy / contract / warranty, as YYYY-MM-DD",
    },
    "issuedOn": {"type": "STRING", "nullable": true, "description": "Date of the invoice or receipt, as YYYY-MM-DD"},
    "category": _enum(ExpenseCategory.values.map((value) => value.name), "Expense category", nullable: true),
    "deadlineType": _enum(DeadlineType.values.map((value) => value.name), "Kind of deadline", nullable: true),
  },
  "required": ["kind", "title", "amount", "currency", "dueOn", "issuedOn", "category", "deadlineType"],
};

Map<String, Object?> _enum(Iterable<String> values, String description, {bool nullable = false}) => {
  "type": "STRING",
  "enum": values.toList(),
  "nullable": nullable,
  "description": description,
};

/// The prompt for [mail] with the rules' [proposal].
String mailPrompt(MailParts mail, InboxProposal proposal) {
  final text = mail.text.length > maxAiTextLength ? mail.text.substring(0, maxAiTextLength) : mail.text;
  String? day(DateTime? date) => date?.toIso8601String().substring(0, "YYYY-MM-DD".length);
  return [
    "From: ${mail.senderName} <${mail.senderAddress}>",
    "Subject: ${mail.subject}",
    if (mail.sentAt case final sent?) "Sent: ${day(sent)}",
    if (mail.files.isNotEmpty) "Attachments: ${mail.files.map((file) => file.name).join(", ")}",
    "",
    text,
    "",
    "Rule-based proposal:",
    "kind: ${proposal.kind.name}",
    "title: ${proposal.title}",
    "amount: ${proposal.amount == null ? null : (proposal.amount! / 100).toStringAsFixed(2)}",
    "currency: ${proposal.currency}",
    "dueOn: ${day(proposal.dueOn)}",
    "issuedOn: ${day(proposal.issuedOn)}",
    "category: ${proposal.category?.name}",
    "deadlineType: ${proposal.deadlineType?.name}",
  ].join("\n");
}

/// The attachments that fit in one request, PDFs first.
List<MailFile> aiFiles(List<MailFile> files) {
  final sorted = [...files]
    ..sort((a, b) => (a.mimeType == "application/pdf" ? 0 : 1) - (b.mimeType == "application/pdf" ? 0 : 1));
  var total = 0;
  return [
    for (final file in sorted)
      if ((total += file.bytes.length) <= maxAiFileBytes) file,
  ];
}

/// The rules' [proposal] checked by the model's [answer]: every value the model gives is validated, and a field
/// it leaves out or gets wrong keeps the rules' value.
InboxProposal mergeAiAnswer(InboxProposal proposal, Map<String, Object?> answer) {
  final kind = _byName(InboxKind.values, answer["kind"]) ?? proposal.kind;
  final amount = _grosze(answer["amount"]);
  final currency = switch (answer["currency"]) {
    final String code when RegExp(r"^[A-Za-z]{3}$").hasMatch(code.trim()) => code.trim().toUpperCase(),
    _ => null,
  };
  final keepsMoney = amount == null;
  return (
    kind: kind,
    title: _text(answer["title"]) ?? proposal.title,
    amount: amount ?? proposal.amount,
    currency: keepsMoney ? proposal.currency : currency ?? proposal.currency,
    dueOn: _date(answer["dueOn"]) ?? (kind == InboxKind.receipt ? null : proposal.dueOn),
    issuedOn: _date(answer["issuedOn"]) ?? proposal.issuedOn,
    category: kind == InboxKind.document
        ? null
        : _byName(ExpenseCategory.values, answer["category"]) ?? proposal.category,
    deadlineType: kind == InboxKind.receipt
        ? null
        : _byName(DeadlineType.values, answer["deadlineType"]) ?? proposal.deadlineType,
  );
}

/// [proposal] checked by [ai], or [proposal] itself when there is no model or it fails. [onError] hears why.
Future<InboxProposal> refineProposal(
  MailAi? ai,
  MailParts mail,
  InboxProposal proposal, {
  void Function(Object error, StackTrace stackTrace)? onError,
}) async {
  if (ai == null) return proposal;
  try {
    final answer = await ai.read(
      instruction: _instruction,
      prompt: mailPrompt(mail, proposal),
      schema: mailSchema,
      files: aiFiles(mail.files),
    );
    return answer == null ? proposal : mergeAiAnswer(proposal, answer);
  } on Exception catch (error, stackTrace) {
    onError?.call(error, stackTrace);
    return proposal;
  }
}

T? _byName<T extends Enum>(List<T> values, Object? name) =>
    name is String ? values.where((value) => value.name == name).firstOrNull : null;

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty || text.toLowerCase() == "null" ? null : text;
}

int? _grosze(Object? value) {
  final number = switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text.replaceAll(",", ".").replaceAll(RegExp(r"\s"), "")),
    _ => null,
  };
  if (number == null || number.isNaN || number <= 0 || number > 100000000) return null;
  return (number * 100).round();
}

DateTime? _date(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r"^(\d{4})-(\d{2})-(\d{2})$").firstMatch(value.trim());
  if (match == null) return null;
  final [year, month, day] = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day || year < 2000 || year > 2100) return null;
  return date;
}
