import "package:domownik/models/assistant_problem.dart";
import "package:domownik/models/photo_reading.dart";
import "package:domownik/widgets/photo_reading_card.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: PhotoReadingCard)
Widget buildPhotoReadingCardUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(16),
  child: PhotoReadingCard(
    reading: context.knobs.object.dropdown(
      label: "reading",
      options: [
        const PhotoReading.reading(),
        const PhotoReading.done(["Kwota", "Sklep", "Data"]),
        const PhotoReading.done([]),
        for (final problem in AssistantProblem.values) PhotoReading.failed(problem),
      ],
    ),
    onRetry: () {},
  ),
);
