import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/connection_actions.dart";
import "package:domownik/widgets/connection_card.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: ConnectionCard)
Widget buildConnectionCardUseCase(BuildContext context) => ConnectionCard(
  icon: AppIcons.cookingPot,
  title: context.knobs.string(label: "title", initialValue: "Cookidoo"),
  hint: context.knobs.string(label: "hint", initialValue: "Lista zakupów z Cookidoo w Waszej liście."),
  error: context.knobs.stringOrNull(label: "error", initialValue: "Cookidoo nie odpowiada."),
  children: const [Text("Połączono: ola@example.com")],
);

@widgetbook.UseCase(name: "Default", type: ConnectionActions)
Widget buildConnectionActionsUseCase(BuildContext context) {
  final busy = context.knobs.boolean(label: "busy");
  return ConnectionActions(
    syncLabel: context.knobs.string(label: "syncLabel", initialValue: "Synchronizuj teraz"),
    onSync: busy ? null : () {},
    reconnect: context.knobs.boolean(label: "reconnect")
        ? (label: "Połącz ponownie", onPressed: busy ? null : () {})
        : null,
    disconnectLabel: context.knobs.string(label: "disconnectLabel", initialValue: "Rozłącz"),
    onDisconnect: busy ? null : () {},
  );
}
