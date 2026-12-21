import "dart:async";

import "package:enough_mail/enough_mail.dart";
import "package:serverpod/serverpod.dart";

import "../ai/ai_model.dart";
import "inbox_delivery.dart";
import "mail_config.dart";
import "mail_reader.dart";

/// Reads the household e-mail: every [interval] it fetches unseen messages from the IMAP inbox, delivers each to
/// its household and marks it seen. Rejected and unaddressed messages are marked seen too, so they are read once.
class InboxPoller {
  InboxPoller(this._pod, this._config, {this.ai, this.interval = const Duration(minutes: 2)});

  final Serverpod _pod;
  final MailConfig _config;

  /// Checks what the rules read from each message; null leaves the rules alone.
  final AiModel? ai;
  final Duration interval;
  Timer? _timer;
  var _running = false;

  /// Largest number of messages handled in one pass; the rest wait for the next one.
  static const batchSize = 25;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(pollOnce()));
    unawaited(pollOnce());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> pollOnce() async {
    if (_running) return;
    _running = true;
    Session? session;
    final client = ImapClient(defaultResponseTimeout: const Duration(seconds: 30));
    try {
      session = await _pod.createSession(enableLogging: false);
      await client.connectToServer(_config.host, _config.port, isSecure: _config.secure);
      await client.login(_config.user, _config.password);
      await client.selectInbox();
      final search = await client.uidSearchMessages();
      final uids = search.matchingSequence?.toList() ?? const <int>[];
      for (final uid in uids.take(batchSize)) {
        final fetched = await client.uidFetchMessage(uid, "BODY.PEEK[]");
        final message = fetched.messages.firstOrNull;
        if (message != null) {
          final result = await _deliver(session, message);
          // A failed delivery stays unseen and is retried on the next pass.
          if (result == null) continue;
        }
        await client.uidMarkSeen(MessageSequence.fromId(uid, isUid: true));
      }
      await client.logout();
    } on Exception catch (error, stackTrace) {
      session?.log(
        "Household e-mail: IMAP pass failed",
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
      _running = false;
      if (client.isConnected) {
        try {
          await client.disconnect();
        } on Exception {
          // The connection is gone already.
        }
      }
      await session?.close();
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
