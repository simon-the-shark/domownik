import "dart:typed_data";

import "package:enough_mail/enough_mail.dart";

import "sender_authentication.dart";

/// A file attached to an e-mail that the household keeps (PDF or photo).
typedef MailFile = ({String name, String mimeType, Uint8List bytes});

/// The parts of an e-mail the household inbox needs.
typedef MailParts = ({
  String messageId,
  String senderName,
  String senderAddress,
  bool senderAuthenticated,
  List<String> recipients,
  String subject,
  String text,
  DateTime? sentAt,
  List<MailFile> files,
});

/// Longest plain text kept with a message.
const maxBodyLength = 4000;

/// Largest file taken from a message (the same limit as attachments uploaded from the app).
const maxFileBytes = 15 * 1024 * 1024;

const _keptTypes = {"application/pdf", "image/jpeg", "image/png", "image/heic", "image/webp"};

/// Reads [message]: sender, every recipient header (forwarding puts the household alias in Delivered-To or
/// X-Original-To), plain text (from HTML when there is no text part) and the PDF and image attachments.
/// [authServId] names the mailbox host in its `Authentication-Results` headers (see [isSenderAuthenticated]).
MailParts readMail(MimeMessage message, {String? authServId}) {
  final from = message.from?.firstOrNull;
  final recipients = <String>{
    for (final address in [...?message.to, ...?message.cc, ...?message.bcc]) address.email.toLowerCase(),
    for (final header in ["delivered-to", "x-original-to", "envelope-to", "x-forwarded-to"])
      for (final value in message.headers?.where((h) => h.lowerCaseName == header) ?? const <Header>[])
        if (value.value case final raw?) ..._addresses(raw),
  };
  final plain = message.decodeTextPlainPart();
  final html = plain == null || plain.trim().isEmpty ? message.decodeTextHtmlPart() : null;
  var text = (html != null ? htmlToText(html) : plain ?? "").replaceAll("\r\n", "\n").trim();
  if (text.length > maxBodyLength) text = text.substring(0, maxBodyLength);

  final files = <MailFile>[];
  final infos = [
    ...message.findContentInfo(),
    ...message.findContentInfo(disposition: ContentDisposition.inline).where((info) => info.fileName != null),
  ];
  for (final info in infos) {
    final part = message.getPart(info.fetchId);
    final mimeType = _mimeType(info.mediaType?.text, info.fileName);
    if (part == null || !_keptTypes.contains(mimeType)) continue;
    final bytes = part.decodeContentBinary();
    if (bytes == null || bytes.isEmpty || bytes.length > maxFileBytes) continue;
    files.add((name: info.fileName ?? "plik", mimeType: mimeType, bytes: bytes));
  }

  final id = message.getHeaderValue("message-id")?.trim();
  final senderAddress = from?.email.toLowerCase() ?? "";
  return (
    messageId: id == null || id.isEmpty ? "${from?.email}-${message.decodeDate()?.toIso8601String()}" : id,
    senderName: from?.personalName?.trim() ?? "",
    senderAddress: senderAddress,
    senderAuthenticated: isSenderAuthenticated(message, senderAddress, authServId: authServId),
    recipients: recipients.toList(),
    subject: message.decodeSubject()?.trim() ?? "",
    text: text,
    sentAt: message.decodeDate()?.toUtc(),
    files: files,
  );
}

Iterable<String> _addresses(String raw) =>
    RegExp(r"[\w.+\-]+@[\w\-]+(\.[\w\-]+)+").allMatches(raw).map((m) => m.group(0)!.toLowerCase());

String _mimeType(String? declared, String? fileName) {
  final type = declared?.toLowerCase();
  if (type != null && type != "application/octet-stream") return type == "image/jpg" ? "image/jpeg" : type;
  final extension = fileName?.split(".").last.toLowerCase();
  return switch (extension) {
    "pdf" => "application/pdf",
    "jpg" || "jpeg" => "image/jpeg",
    "png" => "image/png",
    "heic" => "image/heic",
    "webp" => "image/webp",
    _ => type ?? "application/octet-stream",
  };
}

/// Text of an HTML mail: line breaks for block elements and table cells, tags removed, entities decoded.
String htmlToText(String html) {
  var text = html
      .replaceAll(RegExp(r"<(script|style|head)[^>]*>.*?</\1>", caseSensitive: false, dotAll: true), " ")
      .replaceAll(RegExp(r"<br\s*/?>", caseSensitive: false), "\n")
      .replaceAll(RegExp("</(p|div|tr|li|h[1-6]|table)>", caseSensitive: false), "\n")
      .replaceAll(RegExp("</t[dh]>", caseSensitive: false), " ")
      .replaceAll(RegExp("<[^>]+>"), "");
  const entities = {
    "&nbsp;": " ",
    "&amp;": "&",
    "&lt;": "<",
    "&gt;": ">",
    "&quot;": '"',
    "&#39;": "'",
    "&apos;": "'",
    "&oacute;": "ó",
    "&Oacute;": "Ó",
  };
  for (final MapEntry(:key, :value) in entities.entries) {
    text = text.replaceAll(key, value);
  }
  text = text.replaceAllMapped(RegExp(r"&#(x[0-9a-f]{1,6}|\d{1,7});", caseSensitive: false), (m) {
    final raw = m.group(1)!;
    final code = raw.startsWith(RegExp("x", caseSensitive: false))
        ? int.parse(raw.substring(1), radix: 16)
        : int.parse(raw);
    return code > 0 && code <= 0x10ffff ? String.fromCharCode(code) : " ";
  });
  return text
      .split("\n")
      .map((line) => line.replaceAll(RegExp(r"[ \t ]+"), " ").trim())
      .where((line) => line.isNotEmpty)
      .join("\n");
}
