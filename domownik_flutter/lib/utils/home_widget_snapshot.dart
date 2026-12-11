import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../config/shortcuts_config.dart";
import "../i18n/strings.g.dart";
import "../models/household_state.dart";
import "../models/person_slot.dart";
import "dates.dart";
import "expense_split.dart";
import "format_quantity.dart";
import "money.dart";

/// Deep links the widget buttons open (`domownik://app` + a route location), built by the app layer from its routes.
typedef HomeWidgetLinks = ({
  String shopping,
  String calendar,
  String medicine,
  String settlement,
  String deadlines,
  String newExpense,
});

/// What the widgets are drawn from.
typedef HomeWidgetInputs = ({
  List<ShoppingItem> shopping,
  List<Task> tasks,
  List<Medicine> medicines,
  List<Deadline> deadlines,
  List<Expense> monthExpenses,
  HouseholdState? household,
});

/// What the home-screen widgets show, already worded in the app's language: the native side only lays it out.
/// Sections: shopping (rows with ids, so a row can be ticked off), tasks for today, diabetes supplies, the month's
/// balance and the nearest deadlines; plus links for the buttons.
String homeWidgetSnapshot(HomeWidgetInputs inputs, HomeWidgetLinks links) {
  final (:shopping, :tasks, :medicines, :deadlines, :monthExpenses, :household) = inputs;
  final w = t.shortcuts.widgets;
  final day = today();
  final open = shopping.where((item) => item.checkedAt == null).toList();
  final todays = [
    for (final task in tasks)
      if (task.doneAt == null && task.dueOn != null && daysFromToday(readDay(task.dueOn!)) <= 0) task,
  ];
  final supplies = [
    for (final medicine in medicines)
      if (medicine.kind == MedicineKind.diabetes && medicine.nextPurchaseOn != null) medicine,
  ]..sort((a, b) => a.nextPurchaseOn!.compareTo(b.nextPurchaseOn!));
  final balance = household == null ? null : _balance(monthExpenses, household);
  return jsonEncode({
    "updatedAt": formatTime(clock.now()),
    "shopping": {
      "title": w.shopping,
      "empty": w.shoppingEmpty,
      "count": open.length,
      "rows": [
        for (final item in open.take(ShortcutsConfig.shoppingRows))
          {"id": item.id?.uuid, "label": item.name, "detail": formatQuantity(item.quantity, item.unit)},
      ],
      "more": open.length > ShortcutsConfig.shoppingRows ? w.more(n: open.length - ShortcutsConfig.shoppingRows) : "",
      "open": links.shopping,
    },
    "tasks": {
      "title": w.tasks,
      "empty": w.tasksEmpty,
      "rows": [
        for (final task in todays.take(ShortcutsConfig.taskRows))
          {"label": task.title, "detail": daysFromToday(readDay(task.dueOn!)) < 0 ? w.overdue : ""},
      ],
      "open": links.calendar,
    },
    "supplies": {
      "title": w.supplies,
      "empty": w.suppliesEmpty,
      "rows": [
        for (final medicine in supplies.take(ShortcutsConfig.supplyRows))
          {"label": medicine.name, "detail": w.purchase(when: _inDays(readDay(medicine.nextPurchaseOn!)))},
      ],
      "open": links.medicine,
    },
    "balance": {
      "title": w.balance(month: t.common.dates.months[day.month - 1]),
      "label": balance?.label ?? "",
      "amount": balance?.amount ?? "",
      "open": links.settlement,
    },
    "deadlines": {
      "title": w.deadlines,
      "empty": w.deadlinesEmpty,
      "rows": [
        for (final deadline in deadlines.where((item) => item.doneAt == null).take(ShortcutsConfig.deadlineRows))
          {"label": deadline.title, "detail": _inDays(readDay(deadline.dueOn))},
      ],
      "open": links.deadlines,
    },
    "expense": {"label": w.newExpense, "open": links.newExpense},
  });
}

String _inDays(DateTime day) => switch (daysFromToday(day)) {
  < 0 => t.deadlines.overdue,
  0 => t.common.dates.today,
  final n => t.common.inDays(n: n),
};

({String label, String amount}) _balance(List<Expense> expenses, HouseholdState household) {
  final b = t.today.balance;
  final balance = balanceA(expenses, household.slotOf);
  final nameA = household.memberBySlot(MemberSlot.a)?.name ?? "A";
  final nameB = household.memberBySlot(MemberSlot.b)?.name ?? "B";
  final partner = household.partner?.name ?? "";
  // Someone outside the settlement sees the balance between A and B.
  final (mine, label) = switch (household.slotOf(household.me?.id)) {
    null when balance == 0 => (0, b.othersSettled(a: nameA, b: nameB)),
    null => (balance, balance > 0 ? b.othersOwe(from: nameB, to: nameA) : b.othersOwe(from: nameA, to: nameB)),
    final slot => switch (slot == PersonSlot.b ? -balance : balance) {
      0 => (0, b.settled),
      final value when value > 0 => (value, b.owesYou(name: partner)),
      final value => (value, b.youOwe(name: partner)),
    },
  };
  return (label: label, amount: formatMoney(mine.abs()));
}
