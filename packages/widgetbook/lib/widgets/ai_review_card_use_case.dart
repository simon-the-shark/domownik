import "package:domownik/models/ai_field.dart";
import "package:domownik/utils/ai_review.dart";
import "package:domownik/widgets/ai_review_card.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AiReviewCard)
Widget buildAiReviewCardUseCase(BuildContext context) {
  final running = context.knobs.boolean(label: "running");
  final verdict = context.knobs.object.dropdown(
    label: "store verdict",
    options: ReviewVerdict.values,
    initialOption: ReviewVerdict.conflict,
  );
  final storeFromAi = context.knobs.boolean(label: "store: AI version picked");
  AiField field(String key, String label, ReviewVerdict verdict, String? rules, String ai) => AiField(
    key: key,
    label: label,
    verdict: verdict,
    rules: rules,
    ai: ai,
    apply: ({required useAi}) {},
    untouched: () => true,
  );
  return Padding(
    padding: const EdgeInsets.all(16),
    child: AiReviewCard(
      running: running,
      fields: running
          ? const []
          : [
              field("total", "Kwota", ReviewVerdict.confirmed, "86,47 zł", "86,47 zł"),
              field("store", "Sklep", verdict, "Biedronk", "Biedronka"),
              field("day", "Data", ReviewVerdict.filled, null, "10.12.2026"),
            ],
      usingAi: {"store": storeFromAi, "day": true},
      onPick: (field, {required useAi}) {},
    ),
  );
}
