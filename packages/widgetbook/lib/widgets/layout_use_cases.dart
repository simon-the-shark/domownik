import "package:domownik/theme/app_icons.dart";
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
  slivers: const [SliverToBoxAdapter(child: Text("Treść"))],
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
    (icon: AppIcons.dotsThree, activeIcon: AppIcons.dotsThreeFill, label: "Więcej"),
  ],
  currentIndex: context.knobs.int.slider(label: "currentIndex", max: 4),
  onSelect: (_) {},
  cameraLabel: "Aparat",
  onCamera: () {},
  child: const Center(child: Text("Treść zakładki")),
);
