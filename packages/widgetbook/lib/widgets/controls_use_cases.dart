import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_chip.dart";
import "package:domownik/widgets/app_date_picker.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik/widgets/error_view.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppIconButton)
Widget buildAppIconButtonUseCase(BuildContext context) => Center(
  child: AppIconButton(
    icon: AppIcons.plus,
    tooltip: context.knobs.string(label: "tooltip", initialValue: "Dodaj"),
    onPressed: () {},
    filled: context.knobs.boolean(label: "filled"),
  ),
);

@widgetbook.UseCase(name: "Default", type: AppChip)
Widget buildAppChipUseCase(BuildContext context) => Center(
  child: AppChip(
    label: context.knobs.string(label: "label", initialValue: "obiad"),
    selected: context.knobs.boolean(label: "selected"),
    icon: context.knobs.boolean(label: "icon") ? AppIcons.heart : null,
    onTap: () {},
  ),
);

@widgetbook.UseCase(name: "Default", type: ErrorView)
Widget buildErrorViewUseCase(BuildContext context) =>
    Center(child: ErrorView(Exception("offline"), stackTrace: StackTrace.empty));

@widgetbook.UseCase(name: "Default", type: AppMonthGrid)
Widget buildAppMonthGridUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(16),
  child: AppMonthGrid(selected: DateTime(2026, 12, 5), onSelected: (_) {}),
);
