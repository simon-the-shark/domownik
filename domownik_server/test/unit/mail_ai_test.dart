import "dart:convert";
import "dart:typed_data";

import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/inbox/mail_ai.dart";
import "package:domownik_server/src/inbox/mail_ai_review.dart";
import "package:domownik_server/src/inbox/mail_classifier.dart";
import "package:domownik_server/src/inbox/mail_reader.dart";
import "package:test/test.dart";

class _FakeAi implements MailAi {
  _FakeAi(this.answer, {this.fails = false});

  final Map<String, Object?>? answer;
  final bool fails;
  final prompts = <String>[];
  final files = <List<MailFile>>[];

  @override
  Future<Map<String, Object?>?> read({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<MailFile> files = const [],
  }) async {
    if (fails) throw const MailAiException("timeout");
    prompts.add(prompt);
    this.files.add(files);
    return answer;
  }
}

MailFile _file(String name, String mimeType, int size) => (name: name, mimeType: mimeType, bytes: Uint8List(size));

MailParts _mail({List<MailFile> files = const []}) => (
  messageId: "<1@example.com>",
  senderName: "PGE Obrót",
  senderAddress: "efaktura@gkpge.pl",
  senderAuthenticated: true,
  recipients: const ["dom+abc@example.com"],
  subject: "Faktura VAT nr 12/2026",
  text: "W załączniku faktura za energię.",
  sentAt: DateTime.utc(2026, 12, 2, 9),
  files: files,
);

const InboxProposal _rules = (
  kind: InboxKind.invoice,
  title: "PGE",
  amount: null,
  currency: null,
  dueOn: null,
  issuedOn: null,
  category: ExpenseCategory.bills,
  deadlineType: null,
);

void main() {
  group("mergeAiAnswer", () {
    test("fills what the rules missed", () {
      final merged = mergeAiAnswer(_rules, {
        "kind": "invoice",
        "title": "PGE Obrót",
        "amount": 1234.56,
        "currency": "pln",
        "dueOn": "2026-12-20",
        "issuedOn": "2026-12-01",
        "category": "bills",
        "deadlineType": "invoice",
      });
      expect(merged.title, "PGE Obrót");
      expect(merged.amount, 123456);
      expect(merged.currency, "PLN");
      expect(merged.dueOn, DateTime.utc(2026, 12, 20));
      expect(merged.issuedOn, DateTime.utc(2026, 12));
      expect(merged.deadlineType, DeadlineType.invoice);
    });

    test("keeps the rules' values when the model gives nonsense", () {
      const rules = (
        kind: InboxKind.invoice,
        title: "PGE",
        amount: 9900,
        currency: "PLN",
        dueOn: null,
        issuedOn: null,
        category: ExpenseCategory.bills,
        deadlineType: null,
      );
      final merged = mergeAiAnswer(rules, {
        "kind": "bill",
        "title": " ",
        "amount": -5,
        "currency": "złoty",
        "dueOn": "2026-02-30",
        "issuedOn": "1 grudnia",
        "category": "energy",
        "deadlineType": null,
      });
      expect(merged.kind, InboxKind.invoice);
      expect(merged.title, "PGE");
      expect(merged.amount, 9900);
      expect(merged.currency, "PLN");
      expect(merged.dueOn, isNull);
      expect(merged.issuedOn, isNull);
      expect(merged.category, ExpenseCategory.bills);
    });

    test("a receipt has no due date and no deadline type", () {
      final merged = mergeAiAnswer(
        (
          kind: InboxKind.unknown,
          title: null,
          amount: null,
          currency: null,
          dueOn: DateTime.utc(2027),
          issuedOn: null,
          category: null,
          deadlineType: DeadlineType.other,
        ),
        {"kind": "receipt", "amount": "45,99", "currency": "PLN", "category": "cosmetics"},
      );
      expect(merged.kind, InboxKind.receipt);
      expect(merged.amount, 4599);
      expect(merged.dueOn, isNull);
      expect(merged.deadlineType, isNull);
      expect(merged.category, ExpenseCategory.cosmetics);
    });
  });

  group("refineProposal", () {
    test("without a model the rules' proposal stays", () async {
      expect(await refineProposal(null, _mail(), _rules), _rules);
    });

    test("a failing model keeps the rules' proposal and reports why", () async {
      Object? reported;
      final result = await refineProposal(
        _FakeAi(null, fails: true),
        _mail(),
        _rules,
        onError: (error, _) => reported = error,
      );
      expect(result, _rules);
      expect(reported, isA<MailAiException>());
    });

    test("sends the message, the rules' proposal and the attachments that fit", () async {
      final ai = _FakeAi({"kind": "invoice", "amount": 10});
      final pdf = _file("faktura.pdf", "application/pdf", 1000);
      final huge = _file("skan.jpg", "image/jpeg", maxAiFileBytes);
      final result = await refineProposal(ai, _mail(files: [huge, pdf]), _rules);
      expect(result.amount, 1000);
      expect(ai.prompts.single, contains("Subject: Faktura VAT nr 12/2026"));
      expect(ai.prompts.single, contains("kind: invoice"));
      expect(ai.files.single, [pdf]);
    });
  });

  group("geminiAnswer", () {
    test("reads the JSON text of the first candidate", () {
      final body = jsonEncode({
        "candidates": [
          {
            "content": {
              "parts": [
                {"text": "{\"kind\": \"receipt\"}"},
              ],
            },
          },
        ],
      });
      expect(geminiAnswer(body), {"kind": "receipt"});
    });

    test("is null for a blocked or broken response", () {
      expect(
        geminiAnswer(
          jsonEncode({
            "promptFeedback": {"blockReason": "SAFETY"},
          }),
        ),
        isNull,
      );
      expect(geminiAnswer("not json"), isNull);
    });
  });
}
