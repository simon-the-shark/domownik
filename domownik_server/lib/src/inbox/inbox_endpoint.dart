import "dart:math";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "inbox_delivery.dart";
import "mail_config.dart";

/// The household e-mail address and who may send to it.
class InboxEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _codeLength = 8;
  static const _codeAlphabet = "abcdefghjkmnpqrstuvwxyz23456789";
  static const maxTrustedSenders = 50;

  /// The address of [space]'s household, created on first use. `address` is null when the server has no mailbox.
  Future<MailboxInfo> mailbox(Session session, UuidValue space) async {
    final user = await _checkMember(session, space);
    final config = MailConfig.fromPasswords(session.serverpod);
    final members = await session.offlineSync.spaces.members(space);
    final own = (await memberAddresses(session, members.keys.toSet())).toList()..sort();
    if (config == null) return MailboxInfo(ownAddresses: own, trustedSenders: const []);
    final mailbox = await _mailboxOf(session, space, user);
    return MailboxInfo(
      address: config.aliasFor(mailbox.code),
      ownAddresses: own,
      trustedSenders: mailbox.trustedSenders,
    );
  }

  /// Replaces the trusted senders (addresses, or `@domain` for a whole supplier).
  Future<MailboxInfo> setTrustedSenders(Session session, UuidValue space, List<String> senders) async {
    final user = await _checkMember(session, space);
    final cleaned = normalizeSenders(senders);
    final current = await _mailboxOf(session, space, user);
    await HouseholdMailbox.db.updateRow(session, current.copyWith(trustedSenders: cleaned));
    return mailbox(session, space);
  }

  Future<HouseholdMailbox> _mailboxOf(Session session, UuidValue space, UuidValue user) async {
    final existing = await HouseholdMailbox.db.findFirstRow(session, where: (t) => t.spaceUuid.equals(space));
    if (existing != null) return existing;
    final random = Random.secure();
    final code = List.generate(_codeLength, (_) => _codeAlphabet[random.nextInt(_codeAlphabet.length)]).join();
    return HouseholdMailbox.db.insertRow(
      session,
      HouseholdMailbox(
        spaceUuid: space,
        code: code,
        ownerUserId: user,
        trustedSenders: const [],
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<UuidValue> _checkMember(Session session, UuidValue space) async {
    final user = session.authenticated!.authUserId;
    final role = await session.offlineSync.spaces.roleOf(user: user, space: space);
    if (role != OfflineSyncSpaceRole.readWrite) throw HouseholdException(reason: HouseholdError.notAMember);
    return user;
  }
}

/// Lowercase, trimmed, valid addresses or `@domain` entries, without duplicates, at most
/// [InboxEndpoint.maxTrustedSenders].
List<String> normalizeSenders(List<String> senders) {
  final valid = RegExp(r"^([\w.+\-]+)?@[\w\-]+(\.[\w\-]+)+$");
  return {
    for (final sender in senders)
      if (sender.trim().toLowerCase() case final value when valid.hasMatch(value)) value,
  }.take(InboxEndpoint.maxTrustedSenders).toList();
}
