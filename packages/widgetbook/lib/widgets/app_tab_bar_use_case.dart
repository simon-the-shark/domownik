import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_tab_bar.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

const _items = <AppTabItem>[
  (icon: AppIcons.house, activeIcon: AppIcons.houseFill, label: "Dziś"),
  (icon: AppIcons.basket, activeIcon: AppIcons.basketFill, label: "Zakupy"),
  (icon: AppIcons.calendarBlank, activeIcon: AppIcons.calendarBlankFill, label: "Kalendarz"),
  (icon: AppIcons.receipt, activeIcon: AppIcons.receiptFill, label: "Wydatki"),
  (icon: AppIcons.dotsThree, activeIcon: AppIcons.dotsThreeFill, label: "Więcej"),
];

@widgetbook.UseCase(name: "Default", type: AppTabBar)
Widget buildAppTabBarUseCase(BuildContext context) => Align(
  alignment: Alignment.bottomCenter,
  child: AppTabBar(
    items: _items,
    currentIndex: context.knobs.int.slider(label: "currentIndex", max: _items.length - 1),
    onSelect: (_) {},
    action: (icon: AppIcons.camera, label: "Aparat", onTap: () {}),
  ),
);
