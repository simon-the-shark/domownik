import "package:enough_mail/enough_mail.dart";

/// Whether the receiving mail server vouched for the From address of [message].
///
/// The From header is free text, so a trusted address alone proves nothing. The mailbox host checks DMARC, DKIM and
/// SPF on arrival and writes the outcome into an `Authentication-Results` header (RFC 8601) above all the others.
/// Only that top-most header is read (or, with [authServId], the first one that host wrote): anything lower down
/// came with the message and could have been written by the sender. The sender passes when DMARC passed, or when a
/// DKIM signature or the SPF envelope domain that passed belongs to the From domain.
bool isSenderAuthenticated(MimeMessage message, String senderAddress, {String? authServId}) {
  final at = senderAddress.lastIndexOf("@");
  if (at < 0) return false;
  final fromDomain = senderAddress.substring(at + 1).toLowerCase();
  if (fromDomain.isEmpty) return false;

  final headers = [
    for (final header in message.headers ?? const <Header>[])
      if (header.lowerCaseName == "authentication-results" && header.value != null) header.value!,
  ];
  final results = authServId == null
      ? headers.take(1).map(parseAuthenticationResults)
      : headers.map(parseAuthenticationResults).where((r) => r.authServId == authServId.toLowerCase()).take(1);

  for (final result in results) {
    for (final check in result.checks) {
      if (check.result != "pass") continue;
      final aligned = switch (check.method) {
        "dmarc" => switch (check.properties["header.from"]) {
          final from? => _aligned(fromDomain, from),
          null => true,
        },
        "dkim" => switch (check.properties["header.d"] ?? check.properties["header.i"]) {
          final signer? => _aligned(fromDomain, _domainOf(signer)),
          null => false,
        },
        "spf" => switch (check.properties["smtp.mailfrom"]) {
          final envelope? => _aligned(fromDomain, _domainOf(envelope)),
          null => false,
        },
        _ => false,
      };
      if (aligned) return true;
    }
  }
  return false;
}

/// One method's outcome in an `Authentication-Results` header, e.g. `dkim=pass header.d=pge.pl`.
typedef AuthCheck = ({String method, String result, Map<String, String> properties});

/// Parses an `Authentication-Results` value: the authserv-id, then `method=result property=value …` per `;`. No checks
/// come out of a value that ends inside quotes or a comment.
({String authServId, List<AuthCheck> checks}) parseAuthenticationResults(String value) {
  final plain = _withoutQuotesAndComments(value);
  if (plain == null) return (authServId: "", checks: const []);
  final [id, ...parts] = plain.replaceAll(RegExp(r"\s+"), " ").split(";");
  final checks = <AuthCheck>[];
  for (final part in parts) {
    // The first "=" ends the name; a value may hold more of them (a forwarder's "SRS0=…=pge.pl=…@…").
    final pairs = [
      for (final word in part.trim().toLowerCase().split(" "))
        if (word.indexOf("=") case final at when at > 0) (name: word.substring(0, at), value: word.substring(at + 1)),
    ];
    if (pairs.isEmpty) continue;
    final (name: method, value: result) = pairs.first;
    checks.add((
      // "dkim/1" names the version of the method, too.
      method: method.split("/").first,
      result: result,
      properties: {for (final (:name, :value) in pairs.skip(1)) name: value},
    ));
  }
  return (authServId: id.trim().split(" ").first.toLowerCase(), checks: checks);
}

/// [value] with comments left out and quoted texts without their quotes, or null when one is not closed. The characters
/// that would mean something outside the quotes become "_": the sender picks the text in them (`smtp.mailfrom="x;
/// dmarc=pass …"@evil.example`), and it must not read as another result.
String? _withoutQuotesAndComments(String value) {
  final plain = StringBuffer();
  var comments = 0;
  var quoted = false;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    final escaped = char == r"\" && (quoted || comments > 0);
    if (escaped) i++;
    if (quoted) {
      if (char == '"') {
        quoted = false;
      } else {
        plain.write(escaped || _separators.hasMatch(char) ? "_" : char);
      }
    } else if (char == "(") {
      comments++;
    } else if (comments > 0) {
      if (char == ")" && --comments == 0) plain.write(" ");
    } else if (char == '"') {
      quoted = true;
    } else {
      plain.write(char);
    }
  }
  return quoted || comments > 0 ? null : plain.toString();
}

final _separators = RegExp(r"[\s;=()]");

String _domainOf(String value) => value.substring(value.lastIndexOf("@") + 1);

/// Relaxed alignment: the same domain, or one a subdomain of the other (`efaktura.pge.pl` and `pge.pl`).
bool _aligned(String a, String b) {
  if (!b.contains(".")) return false;
  return a == b || a.endsWith(".$b") || b.endsWith(".$a");
}
