import "package:domownik/widgets/app_card.dart";
import "package:domownik/widgets/until_read.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: UntilRead)
Widget buildUntilReadUseCase(BuildContext context) => Center(
  child: UntilRead(
    read: context.knobs.boolean(label: "read"),
    child: const AppCard(child: Text("Nic w sejfie")),
  ),
);
