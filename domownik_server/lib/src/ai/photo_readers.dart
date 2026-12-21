import "../generated/protocol.dart";
import "ai_model.dart";
import "ai_values.dart";

/// Reads photos for the app's forms. Each function owns its prompt and schema and checks every value of the answer;
/// null when the model gave no answer.

const _rules = "Use null for what you cannot read. Never invent anything that is not on the photo.";

/// Longest list of ingredients or steps taken from a photo.
const _maxRecipeLines = 100;

String _today(DateTime now) => "Today is ${now.toIso8601String().substring(0, "YYYY-MM-DD".length)}.";

Future<PhotoKind?> readPhotoKind(AiModel ai, AiFile photo) async {
  final answer = await ai.ask(
    instruction:
        "You sort photos taken in a Polish household app. Say what the photo shows. Use null when it is none of the "
        "listed things.",
    prompt: "What does this photo show?",
    schema: objectSchema({
      "kind": enumSchema(
        PhotoKind.values,
        "receipt: a shop receipt or a paid bill; medicine: a medicine box, a blister or a leaflet; document: an "
        "insurance policy, a technical inspection, an ID, a passport, a driving licence, a warranty, a lease or an "
        "invoice to pay; recipe: a recipe from a book, a card or a screen",
      ),
    }),
    files: [photo],
  );
  return aiEnum(PhotoKind.values, answer?["kind"]);
}

Future<ReceiptReading?> readReceipt(AiModel ai, AiFile photo, {required DateTime now}) async {
  final answer = await ai.ask(
    instruction: "You read photos of shop receipts and bills, usually Polish. $_rules",
    prompt: "Read this receipt. ${_today(now)}",
    schema: objectSchema({
      "store": textSchema("The store's brand as people call it, e.g. Biedronka (not Jeronimo Martins), Lidl, Żabka"),
      "total": numberSchema("The total paid (SUMA PLN, DO ZAPŁATY) after discounts, e.g. 86.47"),
      "currency": textSchema("ISO 4217 code of the total, e.g. PLN"),
      "boughtOn": textSchema("Date of the purchase, as YYYY-MM-DD"),
      "category": enumSchema(ExpenseCategory.values, "What the money went on, judging by most of the receipt"),
    }),
    files: [photo],
  );
  if (answer == null) return null;
  return ReceiptReading(
    store: aiText(answer["store"], maxLength: 80),
    total: aiGrosze(answer["total"]),
    currency: aiCurrency(answer["currency"]),
    boughtOn: aiDate(answer["boughtOn"]),
    category: aiEnum(ExpenseCategory.values, answer["category"]),
  );
}

Future<MedicineBoxReading?> readMedicineBox(AiModel ai, AiFile photo, {required DateTime now}) async {
  final answer = await ai.ask(
    instruction: "You read photos of medicine boxes sold in Poland. $_rules",
    prompt: "Read this medicine box. ${_today(now)}",
    schema: objectSchema({
      "name": textSchema(
        "The trade name in large letters, without the strength or the form, e.g. Apap, Ibuprom, Xyzal",
      ),
      "expiresOn": textSchema(
        "Expiry date (EXP, termin ważności) as YYYY-MM-DD; when only a month is printed, its last day",
      ),
    }),
    files: [photo],
  );
  if (answer == null) return null;
  return MedicineBoxReading(name: aiText(answer["name"], maxLength: 80), expiresOn: aiDate(answer["expiresOn"]));
}

Future<DocumentReading?> readDocument(AiModel ai, AiFile photo, {required DateTime now}) async {
  final answer = await ai.ask(
    instruction: "You read photos of documents that have a deadline, usually Polish. $_rules",
    prompt: "Read this document. ${_today(now)}",
    schema: objectSchema({
      "type": enumSchema(DeadlineType.values, "What document it is"),
      "dueOn": textSchema(
        "The date by which something must be done, as YYYY-MM-DD: the last day of the policy, the next inspection, "
        "the expiry date, the payment deadline",
      ),
    }),
    files: [photo],
  );
  if (answer == null) return null;
  return DocumentReading(type: aiEnum(DeadlineType.values, answer["type"]), dueOn: aiDate(answer["dueOn"]));
}

Future<RecipeReading?> readRecipe(AiModel ai, AiFile photo) async {
  final answer = await ai.ask(
    instruction:
        "You read photos of recipes (a cookbook page, a card or a screen), usually in Polish. Keep the recipe's "
        "language and wording. $_rules",
    prompt: "Read this recipe.",
    schema: objectSchema({
      "name": textSchema("The recipe's title"),
      "servings": integerSchema("Number of servings"),
      "minutes": integerSchema("Total time in minutes"),
      "ingredients": {
        "type": "ARRAY",
        "items": {"type": "STRING"},
        "description":
            "One ingredient per item with its amount first, e.g. 300 g mąki. A heading of a group of ingredients is "
            "an item ending with a colon",
      },
      "steps": {
        "type": "ARRAY",
        "items": {"type": "STRING"},
        "description": "One step per item, whole sentences, without numbers",
      },
    }),
    files: [photo],
  );
  if (answer == null) return null;
  return RecipeReading(
    name: aiText(answer["name"], maxLength: 200),
    servings: aiCount(answer["servings"], max: 100),
    minutes: aiCount(answer["minutes"], max: 7 * 24 * 60),
    ingredients: _lines(answer["ingredients"]),
    steps: _lines(answer["steps"]),
  );
}

/// The texts of a list, each on one line, as in the recipe form.
List<String> _lines(Object? value) => [
  if (value is List)
    for (final item in value.take(_maxRecipeLines))
      if (aiText(item, maxLength: 2000) case final text?) text.replaceAll(RegExp(r"\s*\n\s*"), " "),
];
