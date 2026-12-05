import "package:domownik/widgets/app_card.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppCard)
Widget buildAppCardUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(16),
  child: AppCard(
    onTap: context.knobs.boolean(label: "tappable") ? () {} : null,
    child: Text(context.knobs.string(label: "text", initialValue: "W kalendarzu")),
  ),
);
