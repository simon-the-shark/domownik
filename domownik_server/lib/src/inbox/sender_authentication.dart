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

/// Parses an `Authentication-Results` value: the authserv-id, then `method=result property=value …` per `;`.
({String authServId, List<AuthCheck> checks}) parseAuthenticationResults(String value) {
  final clean = value.replaceAll(RegExp(r"\([^)]*\)"), " ").replaceAll(RegExp(r"\s+"), " ");
  final [id, ...parts] = clean.split(";");
  final checks = <AuthCheck>[];
  for (final part in parts) {
    final method = RegExp(r"^\s*([\w-]+)\s*=\s*([\w-]+)").firstMatch(part);
    if (method == null) continue;
    final properties = {
      for (final match in RegExp(r'([\w-]+\.[\w-]+)\s*=\s*("[^"]*"|[^\s;]+)').allMatches(part))
        match.group(1)!.toLowerCase(): match.group(2)!.replaceAll('"', "").toLowerCase(),
    };
    checks.add((
      method: method.group(1)!.toLowerCase(),
      result: method.group(2)!.toLowerCase(),
      properties: properties,
    ));
  }
  return (authServId: id.trim().split(" ").first.toLowerCase(), checks: checks);
}

String _domainOf(String value) => value.substring(value.lastIndexOf("@") + 1);

/// Relaxed alignment: the same domain, or one a subdomain of the other (`efaktura.pge.pl` and `pge.pl`).
bool _aligned(String a, String b) {
  if (!b.contains(".")) return false;
  return a == b || a.endsWith(".$b") || b.endsWith(".$a");
}
