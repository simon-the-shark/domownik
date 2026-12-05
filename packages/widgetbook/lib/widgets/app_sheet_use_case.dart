import "package:domownik/widgets/app_sheet.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppSheet)
Widget buildAppSheetUseCase(BuildContext context) => Align(
  alignment: Alignment.bottomCenter,
  child: AppSheet(
    title: context.knobs.stringOrNull(label: "title", initialValue: "Nowa pozycja"),
    child: Text(context.knobs.string(label: "body", initialValue: "Treść arkusza")),
  ),
);
