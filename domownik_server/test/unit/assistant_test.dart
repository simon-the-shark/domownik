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

  test("an ID: its name, whose it is and the expiry date, but no notes", () async {
    final ai = FakeAiModel({
      "type": "idCard",
      "title": "Dowód osobisty",
      "issuedOn": "2021-03-25",
      "dueOn": "2031-03-25",
      "person": "Olcia",
      "notes": "ABC 123456",
    });
    final id = await readDocument(ai, _photo, now: _now, people: ["Szymon", "Olcia"]);
    expect(
      (id?.type, id?.title, id?.dueOn, id?.person, id?.notes),
      (DeadlineType.idCard, "Dowód osobisty", DateTime.utc(2031, 3, 25), "Olcia", null),
    );
    expect(ai.prompts.single, contains('["Szymon","Olcia"]'));
  });

  test("a document: a stranger is nobody's and the date of issue is not the deadline", () async {
    final document = await readDocument(
      FakeAiModel({
        "type": "warranty",
        "title": "Gwarancja na pralkę\nBosch",
        "issuedOn": "2026-12-01",
        "dueOn": "2026-12-01",
        "person": "Jan Kowalski",
        "notes": "Media Expert",
      }),
      _photo,
      now: _now,
      people: ["Szymon"],
    );
    expect(
      (document?.title, document?.dueOn, document?.person, document?.notes),
      ("Gwarancja na pralkę Bosch", null, null, "Media Expert"),
    );
  });

  test("a medicine box: the substance, the strength and the contents", () async {
    final box = await readMedicineBox(
      FakeAiModel({"name": "Apap", "substance": "Paracetamolum", "strength": "500 mg", "contents": "24 tabl."}),
      _photo,
      now: _now,
    );
    expect((box?.substance, box?.strength, box?.contents), ("Paracetamolum", "500 mg", "24 tabl."));
  });

  test("a receipt from the future has a misread date", () async {
    final receipt = await readReceipt(FakeAiModel({"total": 10, "boughtOn": "2028-12-20"}), _photo, now: _now);
    expect((receipt?.total, receipt?.boughtOn), (1000, null));
  });

  test("fractions of ingredients become decimals", () {
    expect(
      [
        "½ szklanki mleka",
        "1 ½ łyżki oleju",
        "1½ łyżki oleju",
        "1/2 cebuli",
        "2 1/4 szklanki mąki",
        "10 g soli",
        "2 jajka",
        "12/0 x",
      ].map(decimalAmount),
      [
        "0,5 szklanki mleka",
        "1,5 łyżki oleju",
        "1,5 łyżki oleju",
        "0,5 cebuli",
        "2,25 szklanki mąki",
        "10 g soli",
        "2 jajka",
        "12/0 x",
      ],
    );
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
      earlier: ["Na narty kask"],
    );
    expect(
      ai.prompts.single,
      allOf(contains('"name":"Gogle"'), contains("- Na narty kask\n"), contains("Request: Na narty kask i")),
    );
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

  test("the daily limit counts per person, and a use taken back does not count", () {
    final limit = DailyLimit(2);
    expect([limit.take("a", _now), limit.take("a", _now), limit.take("a", _now)], [true, true, false]);
    limit.giveBack("a");
    expect([limit.take("a", _now), limit.take("a", _now), limit.take("b", _now)], [true, false, true]);
  });
}
