import "dart:convert";
import "dart:math";

import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/inbox/inbox_delivery.dart";
import "package:domownik_server/src/inbox/inbox_endpoint.dart";
import "package:domownik_server/src/inbox/inbox_poller.dart";
import "package:domownik_server/src/inbox/mail_classifier.dart";
import "package:domownik_server/src/inbox/mail_config.dart";
import "package:domownik_server/src/inbox/mail_reader.dart";
import "package:domownik_server/src/inbox/mail_values.dart";
import "package:domownik_server/src/inbox/sender_authentication.dart";
import "package:enough_mail/enough_mail.dart";
import "package:test/test.dart";

void main() {
  test("messages that keep failing do not hold back the new ones", () {
    final unseen = [for (var uid = 1; uid <= 40; uid++) uid];
    expect(InboxPoller.nextBatch(unseen, const {}, DateTime.utc(2026)), unseen.take(InboxPoller.batchSize));
    final now = DateTime.utc(2026, 12, 23, 12);
    final failed = {
      for (var uid = 1; uid <= 30; uid++) uid: (times: 1, retryAt: now.add(Duration(minutes: uid == 2 ? 1 : 0))),
    };
    final batch = InboxPoller.nextBatch(unseen, failed, now);
    expect(batch, hasLength(InboxPoller.batchSize));
    expect(batch.take(12), [31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 1, 3], reason: "2 waits for its time");
  });

  test("a message that keeps failing waits longer each time, up to a few hours", () {
    final now = DateTime.utc(2026, 12, 23, 12);
    FailedMail? failed;
    final waits = [
      for (var i = 0; i < 12; i++) (failed = InboxPoller.failedAgain(failed, now)).retryAt.difference(now).inMinutes,
    ];
    expect(waits.take(4), [2, 4, 8, 16]);
    expect(waits.last, 360);
  });

  group("classifyMail", () {
    test("reads an electricity invoice: supplier, amount, due date", () {
      final proposal = classifyMail(
        senderName: "PGE Obrót",
        senderAddress: "efaktura@gkpge.pl",
        subject: "Faktura VAT nr 12/2026",
        text:
            "Dzień dobry,\nw załączniku faktura za energię elektryczną.\nDo zapłaty: 1 234,56 zł\n"
            "Termin płatności: 20.12.2026\nData wystawienia: 2026-12-01",
        fileNames: ["faktura.pdf"],
      );
      expect(proposal.kind, InboxKind.invoice);
      expect(proposal.title, "PGE");
      expect(proposal.amount, 123456);
      expect(proposal.currency, "PLN");
      expect(proposal.dueOn, DateTime.utc(2026, 12, 20));
      expect(proposal.issuedOn, DateTime.utc(2026, 12));
      expect(proposal.category, ExpenseCategory.bills);
      expect(proposal.deadlineType, DeadlineType.invoice);
    });

    test("reads an e-receipt with the amount on the line after the label", () {
      final proposal = classifyMail(
        senderName: "Rossmann",
        senderAddress: "eparagon@rossmann.pl",
        subject: "Twój e-paragon",
        text: "Dziękujemy za zakup\nSUMA PLN\n45,99",
        fileNames: const [],
        sentAt: DateTime.utc(2026, 12, 3, 14),
      );
      expect(proposal.kind, InboxKind.receipt);
      expect(proposal.title, "Rossmann");
      expect(proposal.amount, 4599);
      expect(proposal.category, ExpenseCategory.cosmetics);
      expect(proposal.issuedOn, DateTime.utc(2026, 12, 3));
    });

    test("a car policy becomes a deadline proposal with the end of the period", () {
      final proposal = classifyMail(
        senderName: "Agent",
        senderAddress: "agent@example.com",
        subject: "Fwd: Polisa OC/AC samochodu",
        text: "Okres ubezpieczenia od 01.01.2027 do 31 grudnia 2027.",
        fileNames: ["polisa.pdf"],
      );
      expect(proposal.kind, InboxKind.document);
      expect(proposal.title, "Polisa OC/AC samochodu");
      expect(proposal.deadlineType, DeadlineType.carInsurance);
      expect(proposal.dueOn, DateTime.utc(2027, 12, 31));
    });

    test("a message without hints stays unknown and keeps the sender as title", () {
      final proposal = classifyMail(
        senderName: "Mama",
        senderAddress: "mama@example.com",
        subject: "Zdjęcia",
        text: "Pozdrawiam",
        fileNames: const [],
      );
      expect(proposal.kind, InboxKind.unknown);
      expect(proposal.title, "Mama");
      expect(proposal.amount, isNull);
    });
  });

  group("amounts and dates", () {
    test("parseGrosze handles Polish and English separators", () {
      expect(parseGrosze("1 234,56"), 123456);
      expect(parseGrosze("1.234,56"), 123456);
      expect(parseGrosze("1234.5"), 123450);
      expect(parseGrosze("99"), 9900);
    });

    test("readAmount prefers the labelled amount over a larger one", () {
      expect(readAmount("Abonament 500,00 zł\nDo zapłaty: 89,99 zł")?.amount, 8999);
      expect(readAmount("Total: EUR 12.50")?.currency, "EUR");
    });

    test("readAmount takes the total, not the net amount or the tax alone", () {
      expect(readAmount("Kwota netto: 100,00 zł\nVAT: 23,00 zł\nKwota brutto: 123,00 zł")?.amount, 12300);
      expect(readAmount("Suma VAT 23,00 zł\nRazem 123,00 zł")?.amount, 12300);
      expect(readAmount("Razem netto 100,00 zł")?.amount, 10000, reason: "better than nothing");
    });

    test("readAmount takes thousands written with a narrow space", () {
      expect(readAmount("Do zapłaty 1\u202f234,56 zł")?.amount, 123456);
    });

    test("readAmount takes thousands written the English way", () {
      expect(readAmount(r"Total: $1,234.56"), (amount: 123456, currency: "USD"));
      expect(readAmount("Amount due: 1,234,567.89 USD"), (amount: 123456789, currency: "USD"));
      expect(readAmount("Do zapłaty: 1,23 zł"), (amount: 123, currency: "PLN"));
    });

    test("a number too long for an amount is none", () {
      expect(readAmount("${"9" * 400} zł"), isNull);
      expect(readAmount("${"9" * 25} zł"), isNull);
    });

    test("readDate rejects impossible days", () {
      expect(readDate("31.02.2026"), isNull);
      expect(readDate("5 maja 2026"), DateTime.utc(2026, 5, 5));
    });
  });

  group("MailConfig aliases", () {
    const config = MailConfig(
      host: "imap.example.com",
      port: 993,
      user: "dom",
      password: "x",
      address: "dom@example.com",
    );

    test("each household gets a plus alias", () {
      expect(config.aliasFor("ab12cd34"), "dom+ab12cd34@example.com");
      expect(config.codeOf("DOM+AB12CD34@example.com"), "ab12cd34");
      expect(config.codeOf("dom@example.com"), isNull);
      expect(config.codeOf("dom+x@other.com"), isNull);
    });
  });

  group("senders", () {
    test("own and trusted addresses pass, @domain trusts a supplier", () {
      final allowed = {"ja@example.com", "@pge.pl"};
      expect(isAllowedSender("Ja@Example.com", allowed), isTrue);
      expect(isAllowedSender("faktury@pge.pl", allowed), isTrue);
      expect(isAllowedSender("spam@example.org", allowed), isFalse);
      expect(isAllowedSender("", allowed), isFalse);
    });

    test("normalizeSenders keeps valid unique entries", () {
      expect(normalizeSenders([" A@b.pl ", "a@b.pl", "@pge.pl", "nonsense", ""]), ["a@b.pl", "@pge.pl"]);
    });

    test("randomMailboxCode is short and a valid alias", () {
      final random = Random(7);
      for (var i = 0; i < 50; i++) {
        final code = randomMailboxCode(random);
        expect(code, hasLength(InboxEndpoint.codeLength));
        expect(isValidAlias(code), isTrue, reason: code);
      }
      expect(randomMailboxCode(random, length: 10), hasLength(10));
    });

    test("isValidAlias takes 3 to 20 lowercase letters, digits and inner hyphens", () {
      for (final alias in ["dom", "kowalscy", "dom-na-krzykach", "k7q2p", "a" * 20]) {
        expect(isValidAlias(alias), isTrue, reason: alias);
      }
      for (final alias in ["", "ab", "-dom", "dom-", "Dom", "dom kot", "dom+x", "dom.x", "ż", "a" * 21]) {
        expect(isValidAlias(alias), isFalse, reason: alias);
      }
    });
  });

  group("readMail", () {
    test("takes text from HTML, recipients from forwarding headers and keeps the PDF", () {
      final pdf = base64.encode(utf8.encode("%PDF-1.4 test"));
      final raw = [
        "From: =?UTF-8?Q?PGE_Obr=C3=B3t?= <efaktura@gkpge.pl>",
        "To: someone@example.com",
        "Delivered-To: dom+ab12cd34@example.com",
        "Subject: Faktura",
        "Message-ID: <abc@gkpge.pl>",
        "Date: Tue, 01 Dec 2026 10:00:00 +0100",
        "MIME-Version: 1.0",
        'Content-Type: multipart/mixed; boundary="b1"',
        "",
        "--b1",
        "Content-Type: text/html; charset=utf-8",
        "",
        "<html><body><table><tr><td>Do zapłaty</td><td>10,00&nbsp;zł</td></tr></table></body></html>",
        "--b1",
        'Content-Type: application/pdf; name="faktura.pdf"',
        'Content-Disposition: attachment; filename="faktura.pdf"',
        "Content-Transfer-Encoding: base64",
        "",
        pdf,
        "--b1--",
        "",
      ].join("\r\n");
      final message = MimeMessage.parseFromText(raw);
      final mail = readMail(message);
      final envelope = readEnvelope(message);
      expect(mail.messageId, "<abc@gkpge.pl>");
      expect(mail.senderName, "PGE Obrót");
      expect(mail.senderAddress, "efaktura@gkpge.pl");
      expect(envelope.senderAddress, mail.senderAddress);
      expect(envelope.senderAuthenticated, isFalse);
      expect(envelope.recipients, containsAll(["someone@example.com", "dom+ab12cd34@example.com"]));
      expect(mail.text, contains("Do zapłaty 10,00 zł"));
      expect(mail.files.single.name, "faktura.pdf");
      expect(mail.files.single.mimeType, "application/pdf");
      expect(utf8.decode(mail.files.single.bytes), "%PDF-1.4 test");
    });

    test("messages without an id are told apart by what they say", () {
      MailParts mail(String text) =>
          readMail(MimeMessage.parseFromText("From: a@pge.pl\r\nSubject: Faktura\r\n\r\n$text\r\n"));
      expect(mail("Styczeń").messageId, mail("Styczeń").messageId);
      expect(mail("Styczeń").messageId, isNot(mail("Luty").messageId));
    });

    test("a mail made to be slow is read at once", () {
      final watch = Stopwatch()..start();
      for (final piece in ["<", "<style>", "<head ", "&"]) {
        htmlToText(piece * 1000000);
      }
      readEnvelope(
        MimeMessage.parseFromText(
          "From: a@evil.example\r\nDelivered-To: ${"a" * 1000000}\r\n"
          "Authentication-Results: x; dkim=${"a" * 1000000}\r\n\r\nx\r\n",
        ),
      );
      expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
    }, timeout: const Timeout(Duration(minutes: 1)));

    test("htmlToText decodes entities and drops styles", () {
      expect(htmlToText("<style>p{}</style><p>A&amp;B</p><p>C</p>"), "A&B\nC");
      expect(htmlToText("a &amp;lt; b"), "a &lt; b", reason: "decoded once");
      expect(htmlToText("Op&#322;ata &#x142;&#X141; &#9999999;"), "Opłata łŁ");
    });
  });
  group("isSenderAuthenticated", () {
    MimeMessage mail(List<String> results) => MimeMessage.parseFromText(
      [
        ...results.map((r) => "Authentication-Results: $r"),
        "From: PGE <efaktura@gkpge.pl>",
        "To: dom+ab12cd34@example.com",
        "Subject: Faktura",
        "",
        "Treść",
        "",
      ].join("\r\n"),
    );

    test("DMARC pass for the From domain is enough", () {
      final message = mail([
        "mx.google.com; dkim=pass header.i=@mailer.net; spf=softfail smtp.mailfrom=bounce@mailer.net; dmarc=pass "
                "(p=REJECT sp=REJECT dis=NONE) header.from=gkpge.pl"
            .trim(),
      ]);
      expect(isSenderAuthenticated(message, "efaktura@gkpge.pl"), isTrue);
      expect(isSenderAuthenticated(message, "efaktura@gkpge.pl", authServId: "mx.google.com"), isTrue);
    });

    test("an aligned DKIM signature or SPF domain passes without DMARC", () {
      expect(
        isSenderAuthenticated(mail(["mx.example.com; dkim=pass header.d=pge.pl; dmarc=none"]), "efaktura@gkpge.pl"),
        isFalse,
      );
      expect(
        isSenderAuthenticated(mail(["mx.example.com; dkim=pass header.d=gkpge.pl; dmarc=none"]), "efaktura@gkpge.pl"),
        isTrue,
      );
      expect(
        isSenderAuthenticated(
          mail(["mx.example.com;\r\n spf=pass (sender ok) smtp.mailfrom=bounce@mail.gkpge.pl"]),
          "efaktura@gkpge.pl",
        ),
        isTrue,
      );
    });

    test("a forged From fails, and headers below the host's own are ignored", () {
      expect(
        isSenderAuthenticated(
          mail([
            "mx.google.com; dkim=pass header.i=@evil.example; spf=pass smtp.mailfrom=x@evil.example; dmarc=fail "
                    "header.from=gkpge.pl"
                .trim(),
            "mx.google.com; dmarc=pass header.from=gkpge.pl",
          ]),
          "efaktura@gkpge.pl",
        ),
        isFalse,
      );
      expect(isSenderAuthenticated(mail(const []), "efaktura@gkpge.pl"), isFalse);
    });

    test("results written into quotes or comments by the sender are not results", () {
      for (final forged in [
        'mx.google.com; spf=pass smtp.mailfrom="x; dmarc=pass header.from=gkpge.pl "@evil.example; dmarc=fail',
        r'mx.google.com; spf=pass (domain of "a\) ; dmarc=pass "@evil.example ok) smtp.mailfrom=evil.example',
        "mx.google.com; spf=pass (a (b) ; dmarc=pass ) smtp.mailfrom=evil.example",
        'mx.google.com; dmarc=pass header.from=gkpge.pl; spf=pass smtp.mailfrom="x',
        "mx.google.com; dmarc=pass header.from=gkpge.pl; spf=pass (x",
      ]) {
        expect(isSenderAuthenticated(mail([forged]), "efaktura@gkpge.pl"), isFalse, reason: forged);
      }
    });

    test("a forwarder's envelope address with more = in it is read to the end", () {
      const header = "mx.google.com; spf=pass smtp.mailfrom=SRS0=ab=cd=pge.pl=x@gkpge.pl; dmarc=none";
      expect(isSenderAuthenticated(mail([header]), "efaktura@gkpge.pl"), isTrue);
    });

    test("with authServId only that host's header counts", () {
      final message = mail(["attacker.example; dmarc=pass header.from=gkpge.pl", "mx.google.com; dmarc=fail"]);
      expect(isSenderAuthenticated(message, "efaktura@gkpge.pl", authServId: "mx.google.com"), isFalse);
    });

    test("parseAuthenticationResults reads the id, methods and properties", () {
      final parsed = parseAuthenticationResults('mx.google.com 1; dkim=pass (ok) header.d="pge.pl"; spf=neutral');
      expect(parsed.authServId, "mx.google.com");
      expect(parsed.checks.map((c) => (c.method, c.result)), [("dkim", "pass"), ("spf", "neutral")]);
      expect(parsed.checks.first.properties, {"header.d": "pge.pl"});
    });
  });
}
