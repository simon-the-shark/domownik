import "dart:math";

import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../core/household_access.dart";
import "../generated/protocol.dart";
import "inbox_delivery.dart";
import "mail_config.dart";

/// The household e-mail address and who may send to it.
class InboxEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Short enough to type: the first free one of a few random tries, a longer one only if all were taken.
  static const codeLength = 5;
  static const _codeTries = 5;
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

  /// Picks the household's own address (`<local>+<alias>@<domain>`). The old one stops working at once, so anything
  /// forwarding to it has to be changed too.
  Future<MailboxInfo> setAlias(Session session, UuidValue space, String alias) async {
    final user = await _checkMember(session, space);
    final cleaned = alias.trim().toLowerCase();
    if (!isValidAlias(cleaned)) throw MailboxAliasException(reason: MailboxAliasError.invalid);
    final current = await _mailboxOf(session, space, user);
    if (current.code != cleaned) {
      final taken = await HouseholdMailbox.db.findFirstRow(session, where: (t) => t.code.equals(cleaned));
      if (taken != null) throw MailboxAliasException(reason: MailboxAliasError.taken);
      try {
        await HouseholdMailbox.db.updateRow(session, current.copyWith(code: cleaned));
      } on DatabaseUniqueViolationException {
        // Another household took it since the check.
        throw MailboxAliasException(reason: MailboxAliasError.taken);
      }
    }
    return mailbox(session, space);
  }

  Future<HouseholdMailbox> _mailboxOf(Session session, UuidValue space, UuidValue user) async {
    final random = Random.secure();
    for (var attempt = 0; ; attempt++) {
      final existing = await HouseholdMailbox.db.findFirstRow(session, where: (t) => t.spaceUuid.equals(space));
      if (existing != null) return existing;
      // Nothing is inserted when the code is taken or another phone has just made the mailbox: the next round tells.
      await HouseholdMailbox.db.insert(session, [
        HouseholdMailbox(
          spaceUuid: space,
          code: randomMailboxCode(random, length: attempt < _codeTries ? codeLength : codeLength * 2),
          ownerUserId: user,
          trustedSenders: const [],
          createdAt: DateTime.now().toUtc(),
        ),
      ], ignoreConflicts: true);
    }
  }

  Future<UuidValue> _checkMember(Session session, UuidValue space) =>
      requireMember(session, space, refuse: () => HouseholdException(reason: HouseholdError.notAMember));
}

/// A new household's alias: [length] letters and digits that are hard to mix up (no i, l, o, 0, 1).
String randomMailboxCode(Random random, {int length = InboxEndpoint.codeLength}) {
  const alphabet = "abcdefghjkmnpqrstuvwxyz23456789";
  return List.generate(length, (_) => alphabet[random.nextInt(alphabet.length)]).join();
}

/// 3 to 20 lowercase letters, digits or inner hyphens: safe after "+" with every mail host.
bool isValidAlias(String alias) => RegExp(r"^[a-z0-9](?:[a-z0-9-]{1,18}[a-z0-9])$").hasMatch(alias);

/// Lowercase, trimmed, valid addresses or `@domain` entries, without duplicates, at most
/// [InboxEndpoint.maxTrustedSenders].
List<String> normalizeSenders(List<String> senders) {
  final valid = RegExp(r"^([\w.+\-]+)?@[\w\-]+(\.[\w\-]+)+$");
  return {
    for (final sender in senders)
      if (sender.trim().toLowerCase() case final value when valid.hasMatch(value)) value,
  }.take(InboxEndpoint.maxTrustedSenders).toList();
}
