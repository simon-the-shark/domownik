import "dart:typed_data";

import "package:domownik_server/src/ai/ai_model.dart";
import "package:domownik_server/src/ai/daily_limit.dart";
import "package:domownik_server/src/ai/photo_readers.dart";
import "package:domownik_server/src/ai/photo_type.dart";
import "package:domownik_server/src/ai/rules_assistant.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:test/test.dart";

import "fake_ai_model.dart";

final AiFile _photo = (name: "photo", mimeType: "image/jpeg", bytes: Uint8List(4));
final _now = DateTime(2026, 12, 21, 18);

void main() {
  test("a receipt: the total in grosze, the day, the store and the category", () async {
    final ai = FakeAiModel({
      "store": " Lidl ",
      "total": 86.47,
      "currency": "pln",
      "boughtOn": "2026-12-20",
      "category": "groceries",
    });
    final receipt = await readReceipt(ai, _photo, now: _now);
    expect(
      (receipt?.store, receipt?.total, receipt?.currency, receipt?.boughtOn, receipt?.category),
      ("Lidl", 8647, "PLN", DateTime.utc(2026, 12, 20), ExpenseCategory.groceries),
    );
    expect(ai.files.single, [_photo]);
    expect(ai.prompts.single, contains("2026-12-21"));
  });

  test("nonsense in a receipt is dropped field by field", () async {
    final ai = FakeAiModel({
      "store": "",
      "total": "dużo",
      "currency": "złoty",
      "boughtOn": "2026-02-30",
      "category": "zakupy",
    });
    final receipt = await readReceipt(ai, _photo, now: _now);
    expect([
      receipt?.store,
      receipt?.total,
      receipt?.currency,
      receipt?.boughtOn,
      receipt?.category,
    ], everyElement(isNull));
    expect(await readReceipt(FakeAiModel(null), _photo, now: _now), isNull);
  });

  test("a medicine box, a document and the kind of a photo", () async {
    final box = await readMedicineBox(FakeAiModel({"name": "Apap", "expiresOn": "2027-05-31"}), _photo, now: _now);
    expect((box?.name, box?.expiresOn), ("Apap", DateTime.utc(2027, 5, 31)));
    final document = await readDocument(
      FakeAiModel({"type": "carInsurance", "dueOn": "2027-01-10"}),
      _photo,
      now: _now,
    );
    expect((document?.type, document?.dueOn), (DeadlineType.carInsurance, DateTime.utc(2027, 1, 10)));
    expect(await readPhotoKind(FakeAiModel({"kind": "recipe"}), _photo), PhotoKind.recipe);
    expect(await readPhotoKind(FakeAiModel({"kind": null}), _photo), isNull);
  });

  test("a recipe keeps one line per ingredient and step", () async {
    final recipe = await readRecipe(
      FakeAiModel({
        "name": "Żurek",
        "servings": 4,
        "minutes": 0,
        "ingredients": ["300 g kiełbasy", "", 7, "Sos:"],
        "steps": ["Podsmaż\ncebulę."],
      }),
      _photo,
    );
    expect((recipe?.name, recipe?.servings, recipe?.minutes), ("Żurek", 4, null));
    expect(recipe?.ingredients, ["300 g kiełbasy", "Sos:"]);
    expect(recipe?.steps, ["Podsmaż cebulę."]);
  });

  test("packing rules: sends the rules, drops invalid changes", () async {
    final ai = FakeAiModel({
      "changes": [
        {"action": "add", "key": null, "name": "Kask", "category": "gear", "amount": 1, "tag": "narty"},
        {"action": "change", "key": "r1", "name": "Gogle", "amount": 2, "coldBelow": 5, "hotFrom": 200},
        {"action": "disable", "key": "r1"},
        {"action": "add", "name": "", "amount": 1},
        {"action": "add", "name": "Kask", "amount": 0},
        {"action": "explode", "name": "Kask", "amount": 1},
        "not a rule",
      ],
      "reply": "Dodałem kask.",
    });
    final answer = await proposeRules(
      ai,
      request: "Na narty kask i dwie pary gogli",
      rules: [ListedRule(key: "r1", name: "Gogle", category: PackingCategory.gear, amount: 1, tag: "narty")],
      tags: ["narty"],
      previous: const [],
    );
    expect(ai.prompts.single, allOf(contains('"name":"Gogle"'), contains("Request: Na narty kask")));
    expect(answer?.reply, "Dodałem kask.");
    final [add, change, disable] = answer!.changes;
    expect((add.action, add.rule.key, add.rule.name, add.rule.tag), (RuleAction.add, null, "Kask", "narty"));
    expect((change.rule.key, change.rule.amount, change.rule.coldBelow, change.rule.hotFrom), ("r1", 2, 5, null));
    expect((disable.action, disable.rule.key), (RuleAction.disable, "r1"));
  });

  test("the daily limit counts each person and starts again the next day", () {
    final limit = DailyLimit(2);
    expect([for (var i = 0; i < 3; i++) limit.take("a", _now)], [true, true, false]);
    expect(limit.take("b", _now), isTrue);
    expect(limit.take("a", _now.add(const Duration(days: 1))), isTrue);
  });

  test("photos are told by their first bytes", () {
    expect(photoType(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0])), "image/jpeg");
    expect(photoType(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D])), "image/png");
    expect(photoType(Uint8List.fromList("RIFF1234WEBPVP8".codeUnits)), "image/webp");
    expect(photoType(Uint8List.fromList("\x00\x00\x00\x18ftypheic".codeUnits)), "image/heic");
    expect(photoType(Uint8List.fromList("%PDF-1.7".codeUnits)), isNull);
    expect(photoType(Uint8List(0)), isNull);
  });
}
