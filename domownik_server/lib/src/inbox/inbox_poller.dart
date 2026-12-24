import "dart:math";

import "package:enough_mail/enough_mail.dart";
import "package:serverpod/serverpod.dart";

import "../ai/ai_model.dart";
import "../ai/daily_limit.dart";
import "../core/poller.dart";
import "inbox_delivery.dart";
import "mail_config.dart";
import "mail_reader.dart";

/// How often a message failed since the server started and when it is tried again.
typedef FailedMail = ({int times, DateTime retryAt});

/// Reads the household e-mail: every pass fetches unseen messages from the IMAP inbox, delivers each to its households
/// and marks it seen. Rejected and unaddressed messages are marked seen too, so they are read once.
class InboxPoller extends Poller {
  InboxPoller(
    super.pod,
    this._config, {
    this.ai,
    this.answerTimeout = const Duration(seconds: 30),
    this.downloadTimeout = const Duration(minutes: 5),
  }) : super(name: "Household e-mail: IMAP pass", interval: const Duration(minutes: 2));

  final MailConfig _config;

  /// Checks what the rules read from each message; null leaves the rules alone.
  final AiModel? ai;

  /// How long the mail host may take to answer.
  final Duration answerTimeout;

  /// How long it may take to send a whole message.
  final Duration downloadTimeout;

  /// Largest number of messages handled in one pass; the rest wait for the next one.
  static const batchSize = 25;

  /// Messages of one household the model checks a day; the rules read the rest alone.
  static const dailyAiLimit = 100;

  /// Larger messages are not downloaded; mail hosts take up to 25 or 50 MB.
  static const maxMessageBytes = 50 * 1024 * 1024;

  static const _longestRetryDelay = Duration(hours: 6);

  final _aiLimit = DailyLimit(dailyAiLimit);
  final _failed = <int, FailedMail>{};

  /// The messages for one pass: ones that failed before come last, once their time comes, so they can't keep the others
  /// waiting.
  static List<int> nextBatch(List<int> unseen, Map<int, FailedMail> failed, DateTime now) => [
    ...unseen.where((uid) => !failed.containsKey(uid)),
    ...unseen.where((uid) => !(failed[uid]?.retryAt.isAfter(now) ?? true)),
  ].take(batchSize).toList();

  /// The record of a message that failed again: each wait is twice as long as the one before.
  static FailedMail failedAgain(FailedMail? before, DateTime now) {
    final times = (before?.times ?? 0) + 1;
    final minutes = pow(2, min(times, 10)).toInt();
    return (times: times, retryAt: now.add(Duration(minutes: min(minutes, _longestRetryDelay.inMinutes))));
  }

  @override
  Future<void> poll(Session session) async {
    final client = ImapClient(defaultResponseTimeout: answerTimeout);
    try {
      await client.connectToServer(_config.host, _config.port, isSecure: _config.secure);
      await client.login(_config.user, _config.password);
      await client.selectInbox();
      // Searching and fetching don't take the client's default timeout. Without their own a connection that dies
      // silently would keep this pass, and with it the household e-mail, waiting until the server restarts.
      final search = await client.uidSearchMessages(responseTimeout: answerTimeout);
      final uids = search.matchingSequence?.toList() ?? const <int>[];
      _failed.removeWhere((uid, _) => !uids.contains(uid));
      for (final uid in nextBatch(uids, _failed, DateTime.now())) {
        final DeliveryResult? result;
        try {
          result = await _handle(session, client, uid);
        } on Object {
          // The connection is of no use any more. Should the message be the cause, the others go first next time.
          _failed[uid] = failedAgain(_failed[uid], DateTime.now());
          rethrow;
        }
        // A failed delivery stays unseen and is tried again later.
        if (result == null) {
          _failed[uid] = failedAgain(_failed[uid], DateTime.now());
          continue;
        }
        _failed.remove(uid);
        if (result != DeliveryResult.delivered) session.log("Household e-mail: message ${result.name}");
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

  /// What became of message [uid]; null when its delivery failed. Trouble with the connection is thrown.
  Future<DeliveryResult?> _handle(Session session, ImapClient client, int uid) async {
    final headers = (await client.uidFetchMessage(
      uid,
      "(RFC822.SIZE BODY.PEEK[HEADER])",
      responseTimeout: answerTimeout,
    )).messages.firstOrNull;
    // Deleted meanwhile.
    if (headers == null) return DeliveryResult.unreadable;
    var routes = const <MailRoute>[];
    final refusal = await _guarded(session, () async {
      final routed = await routeMail(session, readEnvelope(headers, authServId: _config.authServId), _config);
      routes = routed.routes;
      return routed.refusal;
    });
    if (routes.isEmpty) return refusal;
    if ((headers.size ?? 0) > maxMessageBytes) return DeliveryResult.tooLarge;

    final fetched = await client.uidFetchMessage(uid, "BODY.PEEK[]", responseTimeout: downloadTimeout);
    final message = fetched.messages.firstOrNull;
    if (message == null) return DeliveryResult.unreadable;
    return _guarded(session, () => deliverMail(session, readMail(message), routes, aiLimit: _aiLimit, ai: ai));
  }

  /// What [read] gives, or null when it failed in a way that may pass.
  Future<DeliveryResult?> _guarded(Session session, Future<DeliveryResult> Function() read) async {
    try {
      return await read();
    } on Exception catch (error, stackTrace) {
      // Storage or database trouble: worth another try.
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
