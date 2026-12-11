import "dart:async";
import "dart:convert";
import "dart:io";

import "package:serverpod/serverpod.dart";

import "mail_reader.dart";

/// A language model that reads one e-mail and answers with a JSON object shaped by a schema. The household inbox
/// uses it to check the rules' proposal (see `refineProposal`); tests use a fake.
abstract interface class MailAi {
  /// The model's answer for [prompt] and [files], or null when it gave none. Throws [MailAiException] when the
  /// service can't be reached or refuses.
  Future<Map<String, Object?>?> read({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<MailFile> files = const [],
  });
}

class MailAiException implements Exception {
  const MailAiException(this.message);

  final String message;

  @override
  String toString() => "MailAiException: $message";
}

/// Gemini through the Gemini Developer API (`generateContent` with a response schema). Configured in
/// `config/passwords.yaml`: `geminiApiKey`, optionally `geminiModel`. Without a key the inbox uses only its rules.
class GeminiMailAi implements MailAi {
  const GeminiMailAi({required this.apiKey, this.model = defaultModel});

  /// A cheap Flash-Lite model: reads text, PDFs and photos well enough for invoices and receipts.
  static const defaultModel = "gemini-3.1-flash-lite";

  static const _timeout = Duration(seconds: 60);

  final String apiKey;
  final String model;

  /// Null when `geminiApiKey` is not set.
  static GeminiMailAi? fromPasswords(Serverpod pod) {
    final key = pod.getPassword("geminiApiKey");
    if (key == null || key.isEmpty) return null;
    final model = pod.getPassword("geminiModel");
    return GeminiMailAi(apiKey: key, model: model == null || model.isEmpty ? defaultModel : model);
  }

  @override
  Future<Map<String, Object?>?> read({
    required String instruction,
    required String prompt,
    required Map<String, Object?> schema,
    List<MailFile> files = const [],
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
    final url = Uri.https("generativelanguage.googleapis.com", "/v1beta/models/$model:generateContent");
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.postUrl(url).timeout(_timeout);
      request.headers
        ..contentType = ContentType.json
        ..set("x-goog-api-key", apiKey);
      request.add(utf8.encode(body));
      final response = await request.close().timeout(_timeout);
      final text = await response.transform(const Utf8Decoder(allowMalformed: true)).join().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) throw MailAiException("Gemini answered ${response.statusCode}");
      return geminiAnswer(text);
    } on SocketException catch (error) {
      throw MailAiException(error.message);
    } on TimeoutException {
      throw const MailAiException("timeout");
    } on HttpException catch (error) {
      throw MailAiException(error.message);
    } on TlsException catch (error) {
      throw MailAiException(error.message);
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
