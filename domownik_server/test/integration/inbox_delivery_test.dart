import "dart:async";
import "dart:convert";
import "dart:io";

import "package:domownik_server/src/ai/daily_limit.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/inbox/inbox_delivery.dart";
import "package:domownik_server/src/inbox/inbox_poller.dart";
import "package:domownik_server/src/inbox/mail_config.dart";
import "package:domownik_server/src/inbox/mail_reader.dart";
import "package:enough_mail/enough_mail.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "../unit/fake_ai_model.dart";
import "test_tools/serverpod_test_tools.dart";

/// An IMAP host with [messages] by uid. It goes silent instead of sending the body of one in [stuck].
class _MailHost {
  _MailHost(this.messages, {this.stuck = const {}});

  final Map<int, String> messages;
  final Set<int> stuck;
  final seen = <int>{};
  final downloaded = <int>[];
  late final ServerSocket _server;

  int get port => _server.port;

  Future<void> start() async {
    _server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_serve);
  }

  Future<void> stop() => _server.close();

  void _serve(Socket socket) {
    void send(String text) => socket.add(utf8.encode(text));
    send("* OK ready\r\n");
    socket.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
      final [tag, ...words] = line.split(" ");
      final command = words.join(" ").toUpperCase();
      final uid = int.tryParse(words.length > 2 ? words[2] : "") ?? 0;
      if (command.startsWith("UID SEARCH")) {
        send("* SEARCH ${messages.keys.where((uid) => !seen.contains(uid)).join(" ")}\r\n");
      } else if (command.startsWith("UID FETCH")) {
        final message = messages[uid]!;
        final headersOnly = command.contains("[HEADER]");
        if (!headersOnly) {
          downloaded.add(uid);
          if (stuck.contains(uid)) return;
        }
        final part = headersOnly ? "${message.split("\r\n\r\n").first}\r\n\r\n" : message;
        final section = headersOnly ? "HEADER" : "";
        send("* $uid FETCH (UID $uid RFC822.SIZE ${message.length} BODY[$section] {${utf8.encode(part).length}}\r\n");
        send("$part)\r\n");
      } else if (command.startsWith("UID STORE")) {
        seen.add(uid);
      }
      send("$tag OK done\r\n");
    }, onError: (_) {});
  }
}

void main() {
  letAnyoneFound();

  withServerpod(
    "Given household e-mail",
    rollbackDatabase: RollbackDatabase.disabled,
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    (sessionBuilder, endpoints) {
      MailConfig config({int port = 1}) => MailConfig(
        host: "127.0.0.1",
        port: port,
        user: "u",
        password: "p",
        address: "dom@example.com",
        secure: false,
      );

      TestSessionBuilder as(UuidValue user) =>
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

      setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

      /// A household that trusts pge.pl; its [owner] may have others, too.
      Future<({UuidValue space, UuidValue owner, String code})> household([UuidValue? owner]) async {
        final user = owner ?? const Uuid().v4obj();
        final space = await endpoints.household.createSpace(as(user));
        await endpoints.inbox.setTrustedSenders(as(user), space, ["@pge.pl"]);
        final mailbox = await HouseholdMailbox.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.spaceUuid.equals(space),
        );
        return (space: space, owner: user, code: mailbox!.code);
      }

      String mail(String id, List<String> codes, {String from = "faktura@pge.pl", String dmarc = "pass"}) => [
        "Authentication-Results: mx.example.com; dmarc=$dmarc header.from=pge.pl",
        "From: PGE <$from>",
        "To: ${codes.map((code) => "dom+$code@example.com").join(", ")}",
        "Subject: Faktura",
        "Message-ID: <$id>",
        "Content-Type: text/plain; charset=utf-8",
        "",
        "Do zapłaty: 123,45 zł",
        "",
      ].join("\r\n");

      Future<List<InboxDocument>> documentsOf(UuidValue space) =>
          InboxDocument.db.find(sessionBuilder.build(), where: (t) => t.spaceEquals(space));

      Future<DeliveryResult> deliver(String raw, {FakeAiModel? ai, DailyLimit? aiLimit}) async {
        final session = sessionBuilder.build();
        final message = MimeMessage.parseFromText(raw);
        final (:routes, :refusal) = await routeMail(session, readEnvelope(message), config());
        if (routes.isEmpty) return refusal;
        return deliverMail(session, readMail(message), routes, aiLimit: aiLimit ?? DailyLimit(9), ai: ai);
      }

      test("a mail to two households reaches both once, also when one person lives in both", () async {
        final first = await household();
        final second = await household(first.owner);
        final id = const Uuid().v4();

        expect(await deliver(mail(id, [first.code])), DeliveryResult.delivered);
        expect(await deliver(mail(id, [first.code, second.code])), DeliveryResult.delivered);
        expect(await deliver(mail(id, [first.code, second.code])), DeliveryResult.duplicate);

        expect((await documentsOf(first.space)).map((d) => d.amount), [12345]);
        expect((await documentsOf(second.space)).map((d) => d.amount), [12345]);
      });

      test("strangers, forged senders and unknown addresses are refused", () async {
        final home = await household();
        final id = const Uuid().v4();
        expect(await deliver(mail(id, [home.code], from: "x@evil.example")), DeliveryResult.senderRejected);
        expect(await deliver(mail(id, [home.code], dmarc: "fail")), DeliveryResult.senderRejected);
        expect(await deliver(mail(id, ["nobody-${home.code}"])), DeliveryResult.noMailbox);
        expect(await documentsOf(home.space), isEmpty);
      });

      test("over the daily limit the model is not asked and the rules' proposal stays", () async {
        final home = await household();
        final ai = FakeAiModel({"title": "Od modelu"});
        final limit = DailyLimit(1);
        await deliver(mail(const Uuid().v4(), [home.code]), ai: ai, aiLimit: limit);
        await deliver(mail(const Uuid().v4(), [home.code]), ai: ai, aiLimit: limit);

        expect(ai.prompts, hasLength(1));
        expect((await documentsOf(home.space)).map((d) => d.amount), [12345, 12345]);
      });

      test("the poller downloads only what a household takes, and a stuck message does not hold the rest", () async {
        final home = await household();
        final host = _MailHost(
          {
            1: mail(const Uuid().v4(), [home.code]),
            2: mail(const Uuid().v4(), [home.code], from: "x@evil.example"),
            3: mail(const Uuid().v4(), [home.code]),
          },
          stuck: {1},
        );
        await host.start();
        addTearDown(host.stop);
        final session = sessionBuilder.build();
        final poller = InboxPoller(
          session.serverpod,
          config(port: host.port),
          answerTimeout: const Duration(seconds: 2),
          downloadTimeout: const Duration(seconds: 2),
        );

        await expectLater(poller.poll(session), throwsA(anything));
        await poller.poll(session);

        expect(host.downloaded, [1, 3]);
        expect(host.seen, {2, 3}, reason: "the stuck one stays unseen for a later try");
        expect(await documentsOf(home.space), hasLength(1));
      });
    },
  );
}
