import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_sheet.dart";
import "package:domownik/widgets/app_sheet_body.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppSheet)
Widget buildAppSheetUseCase(BuildContext context) => Align(
  alignment: Alignment.bottomCenter,
  child: AppSheet(
    title: context.knobs.string(label: "title", initialValue: "Nowa pozycja"),
    onClose: context.knobs.boolean(label: "onClose") ? () {} : null,
    child: Text(context.knobs.string(label: "body", initialValue: "Treść arkusza")),
  ),
);

@widgetbook.UseCase(name: "Default", type: AppSheetBody)
Widget buildAppSheetBodyUseCase(BuildContext context) {
  final rows = context.knobs.int.slider(label: "rows", initialValue: 30, min: 1, max: 60);
  return Align(
    alignment: Alignment.bottomCenter,
    child: AppSheet(
      title: "Nowy wydatek",
      child: AppSheetBody(
        footer: AppButton(
          label: context.knobs.string(label: "footer", initialValue: "Zapisz"),
          expand: true,
          onPressed: () {},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (var i = 1; i <= rows; i++) Text("Pole $i")],
        ),
      ),
    ),
  );
}
