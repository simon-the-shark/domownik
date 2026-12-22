import "dart:typed_data";

import "package:domownik_client/domownik_client.dart";

import "../models/assistant_problem.dart";
import "../models/pending_attachment.dart";

/// The assistant on the server (Gemini): reads photos for the forms and proposes packing rules. Needs the network, so
/// nothing in the app may wait for it. Every method throws when there is no answer; see `assistantProblemOf`.
abstract interface class Assistant {
  /// What the photo shows, or null when it is none of the kinds.
  Future<PhotoKind?> photoKind(PendingAttachment photo);

  Future<ReceiptReading> receipt(PendingAttachment photo);

  Future<MedicineBoxReading> medicineBox(PendingAttachment photo);

  Future<DocumentReading> document(PendingAttachment photo);

  Future<RecipeReading> recipe(PendingAttachment photo);

  Future<RulesAnswer> packingRules({
    required String request,
    required List<ListedRule> rules,
    required List<String> tags,
    required List<RuleProposal> previous,
  });
}

/// [Assistant] of the Domownik server, for members of one household (its space).
class ServerAssistant implements Assistant {
  const ServerAssistant(this._client, this._space);

  final Client _client;
  final UuidValue _space;

  @override
  Future<PhotoKind?> photoKind(PendingAttachment photo) => _client.assistant.photoKind(_space, _bytes(photo));

  @override
  Future<ReceiptReading> receipt(PendingAttachment photo) => _client.assistant.receipt(_space, _bytes(photo));

  @override
  Future<MedicineBoxReading> medicineBox(PendingAttachment photo) =>
      _client.assistant.medicineBox(_space, _bytes(photo));

  @override
  Future<DocumentReading> document(PendingAttachment photo) => _client.assistant.document(_space, _bytes(photo));

  @override
  Future<RecipeReading> recipe(PendingAttachment photo) => _client.assistant.recipe(_space, _bytes(photo));

  @override
  Future<RulesAnswer> packingRules({
    required String request,
    required List<ListedRule> rules,
    required List<String> tags,
    required List<RuleProposal> previous,
  }) => _client.assistant.packingRules(_space, request, rules, tags, previous);

  static ByteData _bytes(PendingAttachment photo) => ByteData.sublistView(photo.bytes);
}

/// Why a question to the [Assistant] failed.
AssistantProblem assistantProblemOf(Object error) => switch (error) {
  AssistantException(reason: AssistantError.notConfigured) => AssistantProblem.notConfigured,
  AssistantException(reason: AssistantError.limit) => AssistantProblem.limit,
  // A server from before the assistant.
  ServerpodClientNotFound() => AssistantProblem.notConfigured,
  ServerpodClientNetworkException() => AssistantProblem.offline,
  _ => AssistantProblem.failed,
};
