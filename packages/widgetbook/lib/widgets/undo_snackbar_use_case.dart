import "package:domownik/widgets/undo_snackbar.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: UndoSnackbar)
Widget buildUndoSnackbarUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(16),
  child: Align(
    alignment: Alignment.bottomCenter,
    child: UndoSnackbar(
      message: context.knobs.string(label: "message", initialValue: "Usunięto „Mleko 2 l”"),
      onUndo: () {},
      actionLabel: context.knobs.stringOrNull(label: "actionLabel"),
    ),
  ),
);
