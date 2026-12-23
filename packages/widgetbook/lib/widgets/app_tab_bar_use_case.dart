import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_side_bar.dart";
import "package:domownik/widgets/app_tab_bar.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

const _items = <AppTabItem>[
  (icon: AppIcons.house, activeIcon: AppIcons.houseFill, label: "Dziś"),
  (icon: AppIcons.basket, activeIcon: AppIcons.basketFill, label: "Zakupy"),
  (icon: AppIcons.calendarBlank, activeIcon: AppIcons.calendarBlankFill, label: "Kalendarz"),
  (icon: AppIcons.receipt, activeIcon: AppIcons.receiptFill, label: "Wydatki"),
  (icon: AppIcons.dotsThreeCircle, activeIcon: AppIcons.dotsThreeCircleFill, label: "Więcej"),
];

@widgetbook.UseCase(name: "Default", type: AppTabBar)
Widget buildAppTabBarUseCase(BuildContext context) => Align(
  alignment: Alignment.bottomCenter,
  child: AppTabBar(
    items: _items,
    currentIndex: context.knobs.int.slider(label: "currentIndex", max: _items.length - 1),
    onSelect: (_) {},
  ),
);

@widgetbook.UseCase(name: "Default", type: AppTab)
Widget buildAppTabUseCase(BuildContext context) => Center(
  child: AppTab(
    item: _items.first,
    active: context.knobs.boolean(label: "active", initialValue: true),
    onTap: () {},
  ),
);

/// A rail in a medium window, with the modules in a wide one: change the viewport.
@widgetbook.UseCase(name: "Default", type: AppSideBar)
Widget buildAppSideBarUseCase(BuildContext context) => Align(
  alignment: Alignment.centerLeft,
  child: AppSideBar(
    items: _items,
    currentIndex: context.knobs.int.slider(label: "currentIndex", max: _items.length - 1),
    onSelect: (_) {},
    modules: [
      (
        icon: AppIcons.cookingPot,
        label: "Przepisy",
        active: context.knobs.boolean(label: "module active"),
        onTap: () {},
        badge: null,
      ),
      (icon: AppIcons.gear, label: "Ustawienia", active: false, onTap: () {}, badge: null),
    ],
  ),
);
