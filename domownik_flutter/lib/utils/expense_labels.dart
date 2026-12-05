import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";

/// Name of an expense category. Shared: expenses and the settlement both group by it.
String expenseCategoryName(ExpenseCategory category) {
  final names = t.common.expenseCategories;
  return switch (category) {
    ExpenseCategory.groceries => names.groceries,
    ExpenseCategory.home => names.home,
    ExpenseCategory.bills => names.bills,
    ExpenseCategory.transport => names.transport,
    ExpenseCategory.health => names.health,
    ExpenseCategory.cosmetics => names.cosmetics,
    ExpenseCategory.eatingOut => names.eatingOut,
    ExpenseCategory.entertainment => names.entertainment,
    ExpenseCategory.clothes => names.clothes,
    ExpenseCategory.gifts => names.gifts,
    ExpenseCategory.travel => names.travel,
    ExpenseCategory.other => names.other,
  };
}

IconData expenseCategoryIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.groceries => AppIcons.basket,
  ExpenseCategory.home => AppIcons.house,
  ExpenseCategory.bills => AppIcons.lightning,
  ExpenseCategory.transport => AppIcons.car,
  ExpenseCategory.health => AppIcons.firstAidKit,
  ExpenseCategory.cosmetics => AppIcons.sparkle,
  ExpenseCategory.eatingOut => AppIcons.cookingPot,
  ExpenseCategory.entertainment => AppIcons.star,
  ExpenseCategory.clothes => AppIcons.tag,
  ExpenseCategory.gifts => AppIcons.heart,
  ExpenseCategory.travel => AppIcons.globe,
  ExpenseCategory.other => AppIcons.dotsThree,
};
