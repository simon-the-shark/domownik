import "package:clock/clock.dart";

import "../../../core/local_ai.dart";
import "../../../models/scanned_photo.dart";
import "../../../utils/ai_review.dart";
import "../../../utils/money.dart";
import "receipt_text.dart";

const _instruction =
    "You check what was read from a photo of a Polish shop receipt. Look at the photo and its text. Answer with the "
    "store name as printed (brand only, e.g. Biedronka, Lidl, Żabka), the total to pay (SUMA PLN) as a number with a "
    "dot for the decimals, and the purchase date as YYYY-MM-DD. Use \"\" for what you cannot read. Correct the rules' "
    "result when the photo shows something else.";

final _schema = objectSchema({"store": stringSchema, "total": stringSchema, "date": stringSchema});

/// The on-device assistant's reading of a receipt, checked against what the rules found; null when it did not answer.
Future<ReceiptScan?> reviewReceipt(LocalAi ai, ScannedPhoto scan, ReceiptScan rules) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: reviewPrompt(
      text: scan.text,
      rules: {
        "store": rules.store,
        "total": rules.total == null ? null : (rules.total! / groszePerZloty).toStringAsFixed(2),
        "date": rules.day?.toIso8601String().substring(0, 10),
      },
    ),
    schema: _schema,
    photo: scan.file.bytes,
  );
  if (answer == null) return null;
  return (
    store: aiText(answer["store"]),
    total: switch (aiText(answer["total"])) {
      final text? => parseMoney(text),
      null => null,
    },
    day: parseAiDate(answer["date"], now: clock.now()),
  );
}
