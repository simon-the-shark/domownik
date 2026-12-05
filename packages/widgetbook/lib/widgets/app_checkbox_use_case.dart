import "package:domownik/widgets/app_checkbox.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppCheckbox)
Widget buildAppCheckboxUseCase(BuildContext context) => Center(
  child: AppCheckbox(
    value: context.knobs.boolean(label: "value"),
    semanticLabel: context.knobs.string(label: "semanticLabel", initialValue: "Mleko"),
    onChanged: context.knobs.boolean(label: "enabled", initialValue: true) ? (_) {} : null,
  ),
);
