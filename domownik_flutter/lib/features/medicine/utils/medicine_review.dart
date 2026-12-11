import "package:clock/clock.dart";

import "../../../core/local_ai.dart";
import "../../../models/scanned_photo.dart";
import "../../../utils/ai_review.dart";
import "box_text.dart";

const _instruction =
    "You check what was read from a photo of a medicine box sold in Poland. Look at the photo and its text. Answer with "
    "the medicine's trade name as printed in large letters (without the strength or the form, e.g. Apap, Ibuprom, "
    "Xyzal) and its expiry date (EXP, Data ważności) as YYYY-MM-DD; when only a month is printed, use its last day. "
    "Use \"\" for what you cannot read. Correct the rules' result when the photo shows something else.";

final _schema = objectSchema({"name": stringSchema, "expires": stringSchema});

/// The on-device assistant's reading of a medicine box, checked against what the rules found; null when it did not
/// answer.
Future<BoxScan?> reviewMedicineBox(LocalAi ai, ScannedPhoto scan, BoxScan rules) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: reviewPrompt(
      text: scan.text,
      rules: {"name": rules.name, "expires": rules.expires?.toIso8601String().substring(0, 10)},
    ),
    schema: _schema,
    photo: scan.file.bytes,
  );
  if (answer == null) return null;
  return (name: aiText(answer["name"]), expires: parseAiDate(answer["expires"], now: clock.now()));
}
