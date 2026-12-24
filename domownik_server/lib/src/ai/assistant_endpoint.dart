import "dart:typed_data";

import "package:serverpod/serverpod.dart";

import "../core/household_access.dart";
import "../generated/protocol.dart";
import "ai_model.dart";
import "daily_limit.dart";
import "photo_readers.dart";
import "photo_type.dart";
import "rules_assistant.dart";

/// The app's assistant: reads photos for the forms and proposes packing rules with Gemini. The prompts live here, so
/// the endpoint can't be used as an open door to the model, and only members of a household get in. Photos are not
/// stored and nothing of them is logged.
class AssistantEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The app sends photos scaled down to about 1 MB.
  static const maxPhotoBytes = 5 * 1024 * 1024;

  /// Questions of one person a day; normal use is a handful.
  static const dailyLimit = 200;

  static const _maxRequestLength = 2000;
  static const _maxRules = 500;

  /// Longest text of all packing rules, proposals and tags together, counted in characters.
  static const _maxRulesLength = 50000;
  static const _maxPeople = 20;
  static const _maxNameLength = 100;

  /// Set in `server.dart` (and by tests); null when the server has no Gemini key.
  static AiModel? model;

  static final _limit = DailyLimit(dailyLimit);

  Future<PhotoKind?> photoKind(Session session, UuidValue space, ByteData photo) =>
      _ask(session, space, (ai) => readPhotoKind(ai, _file(photo)));

  Future<ReceiptReading> receipt(Session session, UuidValue space, ByteData photo) =>
      _answer(session, space, (ai) => readReceipt(ai, _file(photo), now: DateTime.now()));

  Future<MedicineBoxReading> medicineBox(Session session, UuidValue space, ByteData photo) =>
      _answer(session, space, (ai) => readMedicineBox(ai, _file(photo), now: DateTime.now()));

  /// [people] are the household members' names; the reading names one of them when the document is theirs.
  Future<DocumentReading> document(Session session, UuidValue space, ByteData photo, {List<String>? people}) => _answer(
    session,
    space,
    (ai) => readDocument(
      ai,
      _file(photo),
      now: DateTime.now(),
      people: [
        for (final name in (people ?? const <String>[]).take(_maxPeople))
          if (name.length <= _maxNameLength) name,
      ],
    ),
  );

  Future<RecipeReading> recipe(Session session, UuidValue space, ByteData photo) =>
      _answer(session, space, (ai) => readRecipe(ai, _file(photo)));

  /// Changes of the packing [rules] for the person's [request], after the [earlier] ones of the same conversation; see
  /// [proposeRules].
  Future<RulesAnswer> packingRules(
    Session session,
    UuidValue space,
    String request,
    List<ListedRule> rules,
    List<String> tags,
    List<RuleProposal> previous, {
    List<String>? earlier,
  }) => _answer(session, space, (ai) {
    final said = earlier ?? const <String>[];
    final named = [...rules, for (final proposal in previous) proposal.rule];
    final texts = [
      ...tags,
      for (final rule in named) ...[rule.name, ?rule.key, ?rule.tag, ?rule.notTag],
    ];
    if (_lengthOf([request, ...said]) > _maxRequestLength ||
        rules.length > _maxRules ||
        _lengthOf(texts) > _maxRulesLength) {
      throw AssistantException(reason: AssistantError.failed);
    }
    return proposeRules(ai, request: request, rules: rules, tags: tags, previous: previous, earlier: said);
  });

  Future<T> _answer<T extends Object>(Session session, UuidValue space, Future<T?> Function(AiModel ai) ask) async =>
      await _ask(session, space, ask) ?? (throw AssistantException(reason: AssistantError.failed));

  Future<T?> _ask<T extends Object>(Session session, UuidValue space, Future<T?> Function(AiModel ai) ask) async {
    final user = await requireMember(
      session,
      space,
      refuse: () => AssistantException(reason: AssistantError.notMember),
    );
    final ai = model;
    if (ai == null) throw AssistantException(reason: AssistantError.notConfigured);
    if (!_limit.take(user.uuid, DateTime.now())) throw AssistantException(reason: AssistantError.limit);
    try {
      return await ask(ai);
    } on AiException catch (error) {
      session.log("The assistant did not answer: ${error.message}", level: LogLevel.warning);
      throw AssistantException(reason: AssistantError.failed);
    }
  }

  /// How much of the prompt [texts] take; an empty one still takes a line.
  static int _lengthOf(List<String> texts) => texts.fold(0, (total, text) => total + text.length + 1);

  static AiFile _file(ByteData photo) {
    final bytes = Uint8List.sublistView(photo);
    final type = photoType(bytes);
    if (type == null || bytes.length > maxPhotoBytes) throw AssistantException(reason: AssistantError.badPhoto);
    return (name: "photo", mimeType: type, bytes: bytes);
  }
}
