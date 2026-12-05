import "package:domownik/widgets/oczko.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: Oczko)
Widget buildOczkoUseCase(BuildContext context) => Center(
  child: Oczko(
    size: context.knobs.double.slider(label: "size", initialValue: 120, min: 24, max: 240),
    ringOpacity: context.knobs.double.slider(label: "ringOpacity", initialValue: 1, min: 0, max: 1),
  ),
);
