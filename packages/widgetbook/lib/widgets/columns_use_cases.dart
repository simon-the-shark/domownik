import "package:domownik/config/spacing_config.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_card.dart";
import "package:domownik/widgets/masonry_columns.dart";
import "package:domownik/widgets/reading_width.dart";
import "package:domownik/widgets/sliver_cards.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

List<Widget> _cards(BuildContext context) => [
  for (var i = 0; i < context.knobs.int.slider(label: "cards", initialValue: 7, min: 1, max: 24); i++)
    AppCard(child: Text(List.filled(i % 3 + 1, "Karta ${i + 1}").join("\n"))),
];

double _spacing(BuildContext context) =>
    context.knobs.double.slider(label: "spacing", initialValue: AppSpacing.md, max: AppSpacing.xxl);

@widgetbook.UseCase(name: "Default", type: MasonryColumns)
Widget buildMasonryColumnsUseCase(BuildContext context) => SingleChildScrollView(
  child: MasonryColumns(
    spacing: _spacing(context),
    minColumnWidth: context.knobs.double.slider(
      label: "minColumnWidth",
      initialValue: AppSizes.cardMin,
      min: 120,
      max: AppSizes.contentMax,
    ),
    children: _cards(context),
  ),
);

@widgetbook.UseCase(name: "Default", type: SliverCards)
Widget buildSliverCardsUseCase(BuildContext context) => CustomScrollView(
  slivers: [SliverCards(spacing: _spacing(context), children: _cards(context))],
);

@widgetbook.UseCase(name: "Default", type: ReadingWidth)
Widget buildReadingWidthUseCase(BuildContext context) => ReadingWidth(
  child: AppButton(label: "Nie szerzej niż jedna kolumna", expand: true, onPressed: () {}),
);
