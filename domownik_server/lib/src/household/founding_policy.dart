import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/providers/google.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

/// Who may start a household on this server. Everyone else signs in only to join one with an invitation code: an account
/// without a household can do nothing here, so a stranger with a Google account gets neither space nor the Gemini key.
///
/// The e-mails come from `householdFounders` in passwords.yaml (or SERVERPOD_PASSWORD_householdFounders), separated by
/// commas; "*" lets everyone in. Without it the first person founds the household and the door closes behind them.
class FoundingPolicy {
  const FoundingPolicy(this._emails);

  factory FoundingPolicy.parse(String? founders) => FoundingPolicy({
    for (final email in (founders ?? "").split(RegExp(r"[\s,;]+")))
      if (email.isNotEmpty) email.toLowerCase(),
  });

  static const everyone = FoundingPolicy({"*"});

  final Set<String> _emails;

  Future<bool> allows(Session session, UuidValue user) async {
    if (_emails.contains("*")) return true;
    if (_emails.isEmpty) return await OfflineSyncSpaceMember.db.count(session, limit: 1) == 0;
    final account = await GoogleAccount.db.findFirstRow(session, where: (t) => t.authUserId.equals(user));
    return account != null && _emails.contains(account.email.toLowerCase());
  }
}
