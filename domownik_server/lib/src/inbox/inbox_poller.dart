import "package:enough_mail/enough_mail.dart";
import "package:serverpod/serverpod.dart";

import "../ai/ai_model.dart";
import "../core/poller.dart";
import "inbox_delivery.dart";
import "mail_config.dart";
import "mail_reader.dart";

/// Reads the household e-mail: every pass fetches unseen messages from the IMAP inbox, delivers each to its household
/// and marks it seen. Rejected and unaddressed messages are marked seen too, so they are read once.
class InboxPoller extends Poller {
  InboxPoller(super.pod, this._config, {this.ai})
    : super(name: "Household e-mail: IMAP pass", interval: const Duration(minutes: 2));

  final MailConfig _config;

  /// Checks what the rules read from each message; null leaves the rules alone.
  final AiModel? ai;

  /// Largest number of messages handled in one pass; the rest wait for the next one.
  static const batchSize = 25;

  /// Messages whose delivery failed since the server started.
  final _failed = <int>{};

  /// The messages for one pass: ones that failed before come last, so they can't keep the others waiting.
  static List<int> nextBatch(List<int> unseen, Set<int> failed) =>
      [...unseen.where((uid) => !failed.contains(uid)), ...unseen.where(failed.contains)].take(batchSize).toList();

  @override
  Future<void> poll(Session session) async {
    final client = ImapClient(defaultResponseTimeout: const Duration(seconds: 30));
    try {
      await client.connectToServer(_config.host, _config.port, isSecure: _config.secure);
      await client.login(_config.user, _config.password);
      await client.selectInbox();
      final search = await client.uidSearchMessages();
      final uids = search.matchingSequence?.toList() ?? const <int>[];
      _failed.retainAll(uids);
      for (final uid in nextBatch(uids, _failed)) {
        final fetched = await client.uidFetchMessage(uid, "BODY.PEEK[]");
        final message = fetched.messages.firstOrNull;
        if (message != null) {
          final result = await _deliver(session, message);
          // A failed delivery stays unseen and is retried on the next pass.
          if (result == null) {
            _failed.add(uid);
            continue;
          }
        }
        _failed.remove(uid);
        await client.uidMarkSeen(MessageSequence.fromId(uid, isUid: true));
      }
      await client.logout();
    } finally {
      if (client.isConnected) {
        try {
          await client.disconnect();
        } on Exception {
          // The connection is gone already.
        }
      }
    }
  }

  Future<DeliveryResult?> _deliver(Session session, MimeMessage message) async {
    try {
      final result = await deliverMail(session, readMail(message, authServId: _config.authServId), _config, ai: ai);
      if (result != DeliveryResult.delivered) session.log("Household e-mail: message ${result.name}");
      return result;
    } on Exception catch (error, stackTrace) {
      // Storage or database trouble: worth another try on the next pass.
      session.log("Household e-mail: delivery failed", level: LogLevel.error, exception: error, stackTrace: stackTrace);
      return null;
    } on Object catch (error, stackTrace) {
      // A message the reader cannot handle fails the same way every time: mark it seen so it does not block the
      // messages after it.
      session.log(
        "Household e-mail: unreadable message",
        level: LogLevel.error,
        exception: error,
        stackTrace: stackTrace,
      );
      return DeliveryResult.unreadable;
    }
  }
}
