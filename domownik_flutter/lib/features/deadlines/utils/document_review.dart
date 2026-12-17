import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../core/local_ai.dart";
import "../../../models/scanned_photo.dart";
import "../../../utils/ai_review.dart";
import "document_text.dart";

const _instruction =
    "You check what was read from a photo of a Polish document with a deadline (car insurance policy, technical "
    "inspection, passport, ID card, driving licence, warranty, lease, invoice). Look at the photo and its text. Answer "
    "with the document type (one of the listed values) and the date by which something must be done (policy end, next "
    "inspection, expiry, payment due) as YYYY-MM-DD. Use \"\" for what you cannot read. Correct the rules' result when "
    "the photo shows something else.";

final _schema = objectSchema({"type": enumSchema(DeadlineType.values.map((type) => type.name)), "due": stringSchema});

/// The on-device assistant's reading of a document, checked against what the rules found; null when it did not
/// answer.
Future<DocumentScan?> reviewDocument(LocalAi ai, ScannedPhoto scan, DocumentScan rules) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: reviewPrompt(
      text: scan.text,
      rules: {"type": rules.type?.name, "due": rules.due?.toIso8601String().substring(0, 10)},
    ),
    schema: _schema,
    photo: scan.file.bytes,
  );
  if (answer == null) return null;
  return (type: DeadlineType.values.asNameMap()[answer["type"]], due: parseAiDate(answer["due"], now: clock.now()));
}
