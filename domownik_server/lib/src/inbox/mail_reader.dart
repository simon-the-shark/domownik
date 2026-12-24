import "dart:convert";
import "dart:typed_data";

import "package:crypto/crypto.dart";
import "package:enough_mail/enough_mail.dart";

import "../core/html_text.dart";
import "sender_authentication.dart";

/// A file attached to an e-mail that the household keeps (PDF or photo).
typedef MailFile = ({String name, String mimeType, Uint8List bytes});

/// Who sent an e-mail and to whom: all it takes to decide whether to read the rest.
typedef MailEnvelope = ({String senderAddress, bool senderAuthenticated, List<String> recipients});

/// The parts of an e-mail the household inbox needs.
typedef MailParts = ({
  String messageId,
  String senderName,
  String senderAddress,
  String subject,
  String text,
  DateTime? sentAt,
  List<MailFile> files,
});

/// Longest plain text kept with a message.
const maxBodyLength = 4000;

/// Largest file taken from a message (the same limit as attachments uploaded from the app).
const maxFileBytes = 15 * 1024 * 1024;

/// Longest HTML looked through for the text; a newsletter has about 100 kB.
const _maxHtmlLength = 2 * 1024 * 1024;

const _keptTypes = {"application/pdf", "image/jpeg", "image/png", "image/heic", "image/webp"};

/// Reads the headers of [message]: the sender and every recipient header (forwarding puts the household alias in
/// Delivered-To or X-Original-To). [authServId] names the mailbox host in its `Authentication-Results` headers (see
/// [isSenderAuthenticated]).
MailEnvelope readEnvelope(MimeMessage message, {String? authServId}) {
  final senderAddress = _senderAddress(message);
  final recipients = <String>{
    for (final address in [...?message.to, ...?message.cc, ...?message.bcc]) address.email.toLowerCase(),
    for (final header in ["delivered-to", "x-original-to", "envelope-to", "x-forwarded-to"])
      for (final value in message.headers?.where((h) => h.lowerCaseName == header) ?? const <Header>[])
        if (value.value case final raw?) ..._addresses(raw),
  };
  return (
    senderAddress: senderAddress,
    senderAuthenticated: isSenderAuthenticated(message, senderAddress, authServId: authServId),
    recipients: recipients.toList(),
  );
}

String _senderAddress(MimeMessage message) => message.from?.firstOrNull?.email.toLowerCase() ?? "";

/// Reads [message]: plain text (from HTML when there is no text part) and the PDF and image attachments. Only for a
/// message whose [readEnvelope] was accepted.
MailParts readMail(MimeMessage message) {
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
  final senderAddress = _senderAddress(message);
  final subject = message.decodeSubject()?.trim() ?? "";
  final sentAt = message.decodeDate()?.toUtc();
  return (
    messageId: id == null || id.isEmpty
        ? _contentId([
            senderAddress,
            "$sentAt",
            subject,
            text,
            for (final file in files) "${sha256.convert(file.bytes)}",
          ])
        : id,
    senderName: message.from?.firstOrNull?.personalName?.trim() ?? "",
    senderAddress: senderAddress,
    subject: subject,
    text: text,
    sentAt: sentAt,
    files: files,
  );
}

/// The id of a message that came without one: the same message gets the same, another one from the sender does not.
String _contentId(List<String> parts) => "sha256:${sha256.convert(utf8.encode(jsonEncode(parts)))}";

/// The addresses in a header. Cut into words first: a pattern looking for an address anywhere takes hours for a long
/// word that is none.
Iterable<String> _addresses(String raw) => raw.toLowerCase().split(_addressEnds).where(_address.hasMatch);

final _addressEnds = RegExp(r"""[\s<>,;:"'()\[\]]+""");
final _address = RegExp(r"^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$");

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
  var body = html.length > _maxHtmlLength ? html.substring(0, _maxHtmlLength) : html;
  for (final hidden in const ["script", "style", "head"]) {
    body = removeElements(body, hidden);
  }
  final text = replaceTags(
    body,
    (name) => switch (name) {
      "br" ||
      "/p" ||
      "/div" ||
      "/tr" ||
      "/li" ||
      "/h1" ||
      "/h2" ||
      "/h3" ||
      "/h4" ||
      "/h5" ||
      "/h6" ||
      "/table" => "\n",
      "/td" || "/th" => " ",
      _ => "",
    },
  );
  return decodeEntities(text)
      .split("\n")
      .map((line) => line.replaceAll(RegExp(r"\s+"), " ").trim())
      .where((line) => line.isNotEmpty)
      .join("\n");
}
