import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_button.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppButton)
Widget buildAppButtonUseCase(BuildContext context) => Center(
  child: AppButton(
    label: context.knobs.string(label: "label", initialValue: "Dodaj paragon"),
    variant: context.knobs.object.dropdown(label: "variant", options: AppButtonVariant.values),
    size: context.knobs.object.dropdown(label: "size", options: AppButtonSize.values),
    icon: context.knobs.boolean(label: "icon") ? AppIcons.camera : null,
    expand: context.knobs.boolean(label: "expand"),
    onPressed: context.knobs.boolean(label: "enabled", initialValue: true) ? () {} : null,
  ),
);
