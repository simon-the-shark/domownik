import "package:domownik/widgets/app_sheet.dart";
import "package:domownik/widgets/confirm_sheet.dart";
import "package:domownik/widgets/delete_account_button.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: ConfirmSheet)
Widget buildConfirmSheetUseCase(BuildContext context) {
  final fails = context.knobs.boolean(label: "fails");
  return Align(
    alignment: Alignment.bottomCenter,
    child: AppSheet(
      title: "Wypisać się z „Dom”?",
      child: ConfirmSheet(
        paragraphs: [
          context.knobs.string(label: "what happens", initialValue: "Stracisz dostęp do wszystkiego, co wspólne."),
          "Wszystko, co tu jest od Ciebie, zostaje u pozostałych domowników.",
        ],
        confirm: context.knobs.string(label: "confirm", initialValue: "Wypisz mnie"),
        working: context.knobs.string(label: "working", initialValue: "Wypisuję…"),
        errorText: (_) => "Nie udało się wypisać. Sprawdź internet i spróbuj ponownie.",
        onConfirm: () async {
          await Future<void>.delayed(const Duration(seconds: 1));
          if (fails) throw Exception("offline");
        },
      ),
    ),
  );
}

@widgetbook.UseCase(name: "Default", type: DeleteAccountButton)
Widget buildDeleteAccountButtonUseCase(BuildContext context) => Center(
  child: DeleteAccountButton(
    household: null,
    enabled: context.knobs.boolean(label: "enabled", initialValue: true),
    onDelete: () async {},
  ),
);
