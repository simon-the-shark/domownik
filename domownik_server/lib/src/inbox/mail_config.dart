import "package:serverpod/serverpod.dart";

/// The IMAP mailbox behind every household address. One mailbox serves all households: each household gets the
/// plus alias `<local>+<code>@<domain>` of [address] (Gmail, Fastmail, iCloud and most hosts deliver those to the
/// same mailbox). Configured in `config/passwords.yaml`; without `inboxImapHost` the household e-mail is off.
class MailConfig {
  const MailConfig({
    required this.host,
    required this.port,
    required this.user,
    required this.password,
    required this.address,
    this.secure = true,
    this.requireSenderAuth = true,
    this.authServId,
  });

  final String host;
  final int port;
  final String user;
  final String password;

  /// The mailbox's own address; household aliases are made from it.
  final String address;
  final bool secure;

  /// Whether a sender must pass the mailbox host's DMARC / DKIM / SPF check (see `isSenderAuthenticated`). Turn it
  /// off only for a host that writes no `Authentication-Results` header.
  final bool requireSenderAuth;

  /// The host's name in its `Authentication-Results` headers (`mx.google.com` for Gmail); null takes the top one.
  final String? authServId;

  /// Null when the household e-mail is not configured.
  static MailConfig? fromPasswords(Serverpod pod) {
    final host = pod.getPassword("inboxImapHost");
    final user = pod.getPassword("inboxImapUser");
    final password = pod.getPassword("inboxImapPassword");
    if (host == null || user == null || password == null) return null;
    final address = pod.getPassword("inboxAddress") ?? user;
    if (!address.contains("@")) return null;
    return MailConfig(
      host: host,
      port: int.tryParse(pod.getPassword("inboxImapPort") ?? "") ?? 993,
      user: user,
      password: password,
      address: address.toLowerCase(),
      secure: pod.getPassword("inboxImapSecure") != "false",
      requireSenderAuth: pod.getPassword("inboxRequireSenderAuth") != "false",
      authServId: pod.getPassword("inboxAuthServId"),
    );
  }

  /// The household address for [code].
  String aliasFor(String code) {
    final [local, domain] = address.split("@");
    return "$local+$code@$domain";
  }

  /// The household code in [recipient], or null when it is not one of this mailbox's aliases.
  String? codeOf(String recipient) {
    final [local, domain] = address.split("@");
    final parts = recipient.toLowerCase().split("@");
    if (parts.length != 2 || parts[1] != domain) return null;
    final prefix = "$local+";
    if (!parts[0].startsWith(prefix)) return null;
    final code = parts[0].substring(prefix.length);
    return code.isEmpty ? null : code;
  }
}
