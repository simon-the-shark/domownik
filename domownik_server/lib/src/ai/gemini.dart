import "dart:async";
import "dart:convert";
import "dart:io";

import "ai_model.dart";

/// Sends one request to the Gemini API and returns the status code and the body. Replaced in tests.
typedef GeminiTransport = Future<({int status, String body})> Function(
  Uri url,
  Map<String, String> headers,
  String body,
  Duration timeout,
);

/// Gemini through the Gemini Developer API (`generateContent` with a response schema). Configured in
/// `config/passwords.yaml`: `geminiApiKey`, optionally `geminiModel`.
///
/// It uses the cheapest model the key can reach: Google closes older models to new accounts (404), so the first call
/// walks [models] and the ones that are gone are skipped from then on. A model that is overloaded or out of quota is
/// skipped for one call only.
class Gemini implements AiModel {
  Gemini({
    required this.apiKey,
    this.models = cheapestModels,
    this.timeout = const Duration(seconds: 45),
    GeminiTransport? transport,
  }) : _transport = transport ?? _post;

  /// Flash-Lite models that read text, photos and PDFs, cheapest first (USD per million tokens in / out, 12.2026).
  static const cheapestModels = [
    "gemini-2.5-flash-lite", // 0.10 / 0.40, only for accounts that used it before
    "gemini-3.1-flash-lite", // 0.25 / 1.50, shuts down 2027-05-07
    "gemini-3.5-flash-lite", // 0.30 / 2.50
  ];

  final String apiKey;
  final List<String> models;

  /// For the whole call, all tried models together.
  final Duration timeout;
  final GeminiTransport _transport;
  final _gone = <String>{};

  /// Built from `geminiApiKey` and `geminiModel` in the server's passwords, or null without a key. `geminiModel` is
  /// tried before the cheapest ones.
  static Gemini? fromPasswords(String? Function(String name) getPassword) {
    final key = getPassword("geminiApiKey")?.trim() ?? "";
    if (key.isEmpty) return null;
    final model = getPassword("geminiModel")?.trim() ?? "";
    return Gemini(
      apiKey: key,
      models: model.isEmpty ? cheapestModels : [model, ...cheapestModels.where((name) => name != model)],
    );
  }

  @override
  Future<Map<String, Object?>?> ask({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<AiFile> files = const [],
  }) async {
    final body = jsonEncode({
      "systemInstruction": {
        "parts": [
          {"text": instruction},
        ],
      },
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": prompt},
            for (final file in files)
              {
                "inlineData": {"mimeType": file.mimeType, "data": base64Encode(file.bytes)},
              },
          ],
        },
      ],
      "generationConfig": {"responseMimeType": "application/json", "responseSchema": schema, "temperature": 0},
    });
    final elapsed = Stopwatch()..start();
    var status = HttpStatus.notFound;
    // All gone (Google renamed or closed them for a while): look at every one again.
    if (models.every(_gone.contains)) _gone.clear();
    for (final model in models) {
      if (_gone.contains(model)) continue;
      final left = timeout - elapsed.elapsed;
      if (left <= Duration.zero) throw const AiException("timeout");
      final response = await _send(model, body, left);
      status = response.status;
      if (status == HttpStatus.ok) {
        // A cut or broken answer: another model may do better.
        if (geminiAnswer(response.body) case final answer?) return answer;
        continue;
      }
      if (status == HttpStatus.notFound) _gone.add(model);
      if (!_triesNext.contains(status)) break;
    }
    if (status == HttpStatus.ok) return null;
    throw AiException("Gemini answered $status");
  }

  /// Answers after which another model may still work.
  static const _triesNext = {
    HttpStatus.forbidden,
    HttpStatus.notFound,
    HttpStatus.tooManyRequests,
    HttpStatus.internalServerError,
    HttpStatus.serviceUnavailable,
    HttpStatus.gatewayTimeout,
  };

  Future<({int status, String body})> _send(String model, String body, Duration left) async {
    final url = Uri.https("generativelanguage.googleapis.com", "/v1beta/models/$model:generateContent");
    try {
      return await _transport(url, {"x-goog-api-key": apiKey}, body, left);
    } on TimeoutException {
      throw const AiException("timeout");
    } on SocketException catch (error) {
      throw AiException(error.message);
    } on HttpException catch (error) {
      throw AiException(error.message);
    } on TlsException catch (error) {
      throw AiException(error.message);
    }
  }

  static Future<({int status, String body})> _post(
    Uri url,
    Map<String, String> headers,
    String body,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    Future<({int status, String body})> send() async {
      final request = await client.postUrl(url);
      request.headers.contentType = ContentType.json;
      headers.forEach(request.headers.set);
      request.add(utf8.encode(body));
      final response = await request.close();
      final text = await response.transform(const Utf8Decoder(allowMalformed: true)).join();
      return (status: response.statusCode, body: text);
    }

    try {
      return await send().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }
}

/// The JSON object in a `generateContent` response body, or null when there is none.
Map<String, Object?>? geminiAnswer(String responseBody) {
  try {
    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, Object?>) return null;
    final candidates = decoded["candidates"];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map<String, Object?>) return null;
    final content = first["content"];
    if (content is! Map<String, Object?>) return null;
    final parts = content["parts"];
    if (parts is! List) return null;
    final text = [
      for (final part in parts)
        if (part is Map<String, Object?> && part["text"] is String && part["thought"] != true) part["text"]! as String,
    ].join();
    final answer = jsonDecode(text);
    return answer is Map<String, Object?> ? answer : null;
  } on FormatException {
    return null;
  }
}
