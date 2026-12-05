import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/status_badge.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: StatusBadge)
Widget buildStatusBadgeUseCase(BuildContext context) => Center(
  child: StatusBadge(
    label: context.knobs.string(label: "label", initialValue: "za 7 dni"),
    tone: context.knobs.object.dropdown(label: "tone", options: StatusTone.values),
    icon: context.knobs.boolean(label: "icon") ? AppIcons.clock : null,
  ),
);
