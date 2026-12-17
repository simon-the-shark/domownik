import "../../../core/local_ai.dart";
import "../../../models/photo_kind.dart";
import "../../../models/scanned_photo.dart";
import "../../../utils/ai_review.dart";

const _instruction =
    "You sort photos taken in a Polish household app. Look at the photo and its text and answer what it shows: "
    "receipt (a shop receipt or a bill), medicine (a medicine box, a blister, a leaflet), document (an insurance "
    "policy, a technical inspection, an ID, a passport, a driving licence, a warranty, a lease, an invoice with a "
    "payment date) or recipe (a recipe from a book, a card or a screen). Use \"\" when it is none of them.";

final _schema = objectSchema({"kind": enumSchema(PhotoKind.values.map((kind) => kind.name))});

/// What the on-device assistant thinks the photo shows, or null when it does not know or did not answer.
Future<PhotoKind?> reviewPhotoKind(LocalAi ai, ScannedPhoto scan) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: reviewPrompt(text: scan.text, rules: {"kind": null}),
    schema: _schema,
    photo: scan.file.bytes,
  );
  return PhotoKind.values.asNameMap()[answer?["kind"]];
}
