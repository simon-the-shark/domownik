import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:domownik_server/src/ai/ai_model.dart";
import "package:domownik_server/src/ai/gemini.dart";
import "package:domownik_server/src/core/http_sender.dart";
import "package:test/test.dart";

const _schema = {"type": "OBJECT"};

String _body(Map<String, Object?> answer) => jsonEncode({
  "candidates": [
    {
      "content": {
        "parts": [
          {"text": "thinking", "thought": true},
          {"text": jsonEncode(answer)},
        ],
      },
    },
  ],
});

void main() {
  late List<String> called;
  late List<Map<String, Object?>> sent;

  Gemini gemini(Map<String, int> statuses, {List<String> models = const ["a", "b", "c"]}) => Gemini(
    apiKey: "key",
    models: models,
    transport: (url, headers, body, timeout) async {
      expect(headers["x-goog-api-key"], "key");
      expect(url.query, isEmpty);
      final model = url.path.split("/").last.split(":").first;
      called.add(model);
      sent.add(jsonDecode(body) as Map<String, Object?>);
      final status = statuses[model] ?? HttpStatus.ok;
      return (status: status, body: status == HttpStatus.ok ? _body({"model": model}) : "{}");
    },
  );

  Future<Map<String, Object?>?> ask(Gemini ai, {List<AiFile> files = const []}) =>
      ai.ask(instruction: "Read", prompt: "What is it?", schema: _schema, files: files);

  setUp(() {
    called = [];
    sent = [];
  });

  test("asks the cheapest model first and sends the photo and the schema", () async {
    final ai = gemini({});
    final photo = (name: "photo", mimeType: "image/jpeg", bytes: Uint8List.fromList([1, 2, 3]));
    expect(await ask(ai, files: [photo]), {"model": "a"});
    expect(called, ["a"]);
    expect(sent.single["contents"], [
      {
        "role": "user",
        "parts": [
          {"text": "What is it?"},
          {
            "inlineData": {"mimeType": "image/jpeg", "data": "AQID"},
          },
        ],
      },
    ]);
    expect(sent.single["generationConfig"], containsPair("responseSchema", _schema));
  });

  test("a model closed to this account is skipped for good", () async {
    final ai = gemini({"a": HttpStatus.notFound});
    expect(await ask(ai), {"model": "b"});
    expect(await ask(ai), {"model": "b"});
    expect(called, ["a", "b", "b"]);
  });

  test("an overloaded model is skipped only this time", () async {
    final statuses = {"a": HttpStatus.serviceUnavailable};
    final ai = gemini(statuses);
    expect(await ask(ai), {"model": "b"});
    statuses.clear();
    expect(await ask(ai), {"model": "a"});
  });

  test("an answer that is not JSON goes to the next model, and is no answer when all fail", () async {
    Gemini broken(Set<String> models) => Gemini(
      apiKey: "key",
      models: const ["a", "b"],
      transport: (url, _, _, _) async {
        final model = url.path.split("/").last.split(":").first;
        return (status: HttpStatus.ok, body: models.contains(model) ? "{}" : _body({"model": model}));
      },
    );
    expect(await ask(broken({"a"})), {"model": "b"});
    expect(await ask(broken({"a", "b"})), isNull);
  });

  test("a bad request is not repeated with other models", () async {
    await expectLater(ask(gemini({"a": HttpStatus.badRequest})), throwsA(isA<AiException>()));
    expect(called, ["a"]);
  });

  test("when all are gone it fails, and looks at them again the next time", () async {
    final statuses = {
      for (final model in ["a", "b", "c"]) model: HttpStatus.notFound,
    };
    final ai = gemini(statuses);
    await expectLater(ask(ai), throwsA(isA<AiException>()));
    statuses.clear();
    expect(await ask(ai), {"model": "a"});
  });

  test("a timeout is an AiException", () async {
    final ai = Gemini(apiKey: "key", transport: (_, _, _, _) => throw const HttpUnreachable("timeout"));
    await expectLater(ask(ai), throwsA(isA<AiException>()));
  });

  test("the key and an own model come from the passwords", () {
    expect(Gemini.fromPasswords((_) => null), isNull);
    expect(Gemini.fromPasswords((name) => name == "geminiApiKey" ? " " : null), isNull);
    expect(Gemini.fromPasswords((name) => name == "geminiApiKey" ? "k" : null)?.models, Gemini.cheapestModels);
    expect(Gemini.fromPasswords((name) => name == "geminiApiKey" ? "k" : "gemini-3.5-flash-lite")?.models, [
      "gemini-3.5-flash-lite",
      "gemini-2.5-flash-lite",
      "gemini-3.1-flash-lite",
    ]);
  });

  test("a blocked or broken response has no answer", () {
    expect(geminiAnswer(_body({"kind": "receipt"})), {"kind": "receipt"});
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
}
