import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_choice_picker.dart";
import "package:domownik/widgets/app_screen.dart";
import "package:domownik/widgets/app_segmented_control.dart";
import "package:domownik/widgets/empty_state.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppScreen)
Widget buildAppScreenUseCase(BuildContext context) => AppScreen(
  title: context.knobs.string(label: "title", initialValue: "Dziś"),
  subtitle: context.knobs.stringOrNull(label: "subtitle", initialValue: "czwartek, 3 grudnia"),
  subtitleTrailing: context.knobs.boolean(label: "subtitleTrailing") ? const Text("zsynchronizowano") : null,
  slivers: const [SliverToBoxAdapter(child: Text("Treść"))],
  side: context.knobs.boolean(label: "side") ? const [SliverToBoxAdapter(child: Text("Kolumna boczna"))] : const [],
  sideFirst: context.knobs.boolean(label: "sideFirst"),
  wide: context.knobs.boolean(label: "wide"),
  onBack: context.knobs.boolean(label: "onBack") ? () {} : null,
  footer: context.knobs.boolean(label: "footer") ? AppButton(label: "Zapisz", expand: true, onPressed: () {}) : null,
);

@widgetbook.UseCase(name: "Default", type: EmptyState)
Widget buildEmptyStateUseCase(BuildContext context) => EmptyState(
  message: context.knobs.string(label: "message", initialValue: "Dodaj pierwszy przepis"),
  actionLabel: context.knobs.stringOrNull(label: "actionLabel", initialValue: "Dodaj przepis"),
  onAction: () {},
  icon: AppIcons.cookingPot,
);

@widgetbook.UseCase(name: "Default", type: AppSegmentedControl)
Widget buildAppSegmentedControlUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(16),
  child: AppSegmentedControl<int>(
    segments: const [(0, "Jak system"), (1, "Jasny"), (2, "Ciemny")],
    selected: context.knobs.int.slider(label: "selected", max: 2),
    onChanged: (_) {},
  ),
);

@widgetbook.UseCase(name: "Default", type: TabShell)
Widget buildTabShellUseCase(BuildContext context) => TabShell(
  items: const [
    (icon: AppIcons.house, activeIcon: AppIcons.houseFill, label: "Dziś"),
    (icon: AppIcons.basket, activeIcon: AppIcons.basketFill, label: "Zakupy"),
    (icon: AppIcons.calendarBlank, activeIcon: AppIcons.calendarBlankFill, label: "Kalendarz"),
    (icon: AppIcons.receipt, activeIcon: AppIcons.receiptFill, label: "Wydatki"),
    (icon: AppIcons.dotsThreeCircle, activeIcon: AppIcons.dotsThreeCircleFill, label: "Więcej"),
  ],
  currentIndex: context.knobs.int.slider(label: "currentIndex", max: 4),
  onSelect: (_) {},
  onBackToFirst: () {},
  modules: [(icon: AppIcons.cookingPot, label: "Przepisy", active: false, onTap: () {}, badge: null)],
  child: const Center(child: Text("Treść zakładki")),
);

@widgetbook.UseCase(name: "Default", type: AppChoicePicker)
Widget buildAppChoicePickerUseCase(BuildContext context) {
  const names = ["Moje", "Ola", "Kuba", "Babcia", "Wspólne"];
  final count = context.knobs.int.slider(label: "options", initialValue: 3, min: 2, max: names.length);
  return Padding(
    padding: const EdgeInsets.all(16),
    child: AppChoicePicker<int>(
      segments: [for (var i = 0; i < count; i++) (i, names[i])],
      selected: context.knobs.int.slider(label: "selected", max: count - 1),
      onChanged: (_) {},
    ),
  );
}
