import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../config/shortcuts_config.dart";
import "../i18n/strings.g.dart";
import "../models/household_state.dart";
import "../models/person_slot.dart";
import "dates.dart";
import "expense_currency.dart";
import "expense_split.dart";
import "format_quantity.dart";
import "money.dart";

/// Deep links the widget buttons open (`domownik://app` + a route location), built by the app layer from its routes.
typedef HomeWidgetLinks = ({
  String shopping,
  String addToShopping,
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

  /// The "Zadania" widget lists tasks without a due date too (a setting).
  bool undatedTasks,
});

/// What the home-screen widgets show, already worded in the app's language: the native side only lays it out and
/// picks how many rows fit.
///
/// - `shopping`: rows with ids (a row can be ticked off on the widget), the count and an "add" link;
/// - `today`: one list, most pressing first: tasks due today or overdue, then supplies to buy and deadlines within
///   [ShortcutsConfig.todayHorizonDays]; when it is empty, `next` names the nearest thing after that;
/// - `tasks`: my and shared tasks still to do, by due day (overdue first), with ids (a row can be ticked off on the
///   widget); the ones without a day come last, and only with `undatedTasks`;
/// - `deadlines`: the nearest deadline as a big number of days, then the ones after it;
/// - `balance`: the month's balance, `settled` when nobody owes anything; empty while A or B is missing;
/// - `expense`: the quick expense button.
String homeWidgetSnapshot(HomeWidgetInputs inputs, HomeWidgetLinks links) {
  final (:shopping, :tasks, :medicines, :deadlines, :monthExpenses, :household, :undatedTasks) = inputs;
  final w = t.shortcuts.widgets;
  final day = today();
  final open = shopping.where((item) => item.checkedAt == null).toList();
  final balance = household == null || !household.hasSettlingPair ? null : _balance(monthExpenses, household);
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
      "add": {"label": w.add, "open": links.addToShopping},
    },
    "today": _today(tasks, medicines, deadlines, links),
    "tasks": _tasks(tasks, links, undated: undatedTasks),
    "deadlines": _deadlines(deadlines, links),
    "balance": {
      "title": w.balance(month: t.common.dates.months[day.month - 1]),
      "label": balance?.label ?? "",
      "amount": balance?.amount ?? "",
      "settled": balance?.settled ?? false,
      "open": links.settlement,
    },
    "expense": {"label": w.newExpense, "open": links.newExpense},
  });
}

/// Something on the "Dziś" widget: a task, a supply to buy or a deadline.
typedef _Due = ({String label, String detail, String kind, DateTime day, String open});

Map<String, Object?> _today(
  List<Task> tasks,
  List<Medicine> medicines,
  List<Deadline> deadlines,
  HomeWidgetLinks links,
) {
  final w = t.shortcuts.widgets;
  final day = today();
  final todays = [
    for (final task in tasks)
      if (task.doneAt == null && task.dueOn != null && daysFromToday(readDay(task.dueOn!)) <= 0)
        (
          label: task.title,
          detail: daysFromToday(readDay(task.dueOn!)) < 0 ? w.overdue : "",
          kind: "task",
          day: readDay(task.dueOn!),
          open: links.calendar,
        ),
  ]..sort((a, b) => a.day.compareTo(b.day));
  final later = <_Due>[
    for (final medicine in medicines)
      if (medicine.kind == MedicineKind.diabetes && medicine.nextPurchaseOn != null)
        (
          label: medicine.name,
          detail: w.purchase(when: _inDays(readDay(medicine.nextPurchaseOn!))),
          kind: "supply",
          day: readDay(medicine.nextPurchaseOn!),
          open: links.medicine,
        ),
    for (final deadline in deadlines)
      if (deadline.doneAt == null)
        (
          label: deadline.title,
          detail: _inDays(readDay(deadline.dueOn)),
          kind: "deadline",
          day: readDay(deadline.dueOn),
          open: links.deadlines,
        ),
  ]..sort((a, b) => a.day.compareTo(b.day));
  final soon = [
    for (final item in later)
      if (daysFromToday(item.day) <= ShortcutsConfig.todayHorizonDays) item,
  ];
  final rows = [...todays, ...soon];
  final next = rows.isEmpty ? later.firstOrNull : null;
  return {
    "title": t.common.dates.today,
    "date": "${t.common.dates.weekdaysLong[day.weekday - 1]}, ${formatDay(day)}",
    "empty": w.todayEmpty,
    "next": next == null ? "" : w.next(label: next.label, when: _inDays(next.day)),
    "rows": [
      for (final item in rows.take(ShortcutsConfig.todayRows))
        {
          "label": item.label,
          "detail": item.detail,
          "kind": item.kind,
          "urgent": daysFromToday(item.day) < 0,
          "open": item.open,
        },
    ],
    "open": links.calendar,
  };
}

Map<String, Object?> _tasks(List<Task> tasks, HomeWidgetLinks links, {required bool undated}) {
  final w = t.shortcuts.widgets;
  final open = tasks.where((task) => task.doneAt == null);
  final dated = open.where((task) => task.dueOn != null).toList()..sort((a, b) => a.dueOn!.compareTo(b.dueOn!));
  final rows = [
    ...dated,
    if (undated)
      ...open.where((task) => task.dueOn == null).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
  ];
  return {
    "title": w.tasks,
    "empty": w.tasksEmpty,
    "count": rows.length,
    "rows": [
      for (final task in rows.take(ShortcutsConfig.taskRows))
        {
          "id": task.id?.uuid,
          "label": task.title,
          "detail": switch (task.dueOn) {
            final due? => _inDays(readDay(due)),
            null => w.noDate,
          },
          "urgent": task.dueOn != null && daysFromToday(readDay(task.dueOn!)) < 0,
        },
    ],
    "open": links.calendar,
  };
}

Map<String, Object?> _deadlines(List<Deadline> deadlines, HomeWidgetLinks links) {
  final w = t.shortcuts.widgets;
  final active = deadlines.where((item) => item.doneAt == null).toList()..sort((a, b) => a.dueOn.compareTo(b.dueOn));
  final nearest = active.firstOrNull;
  final rest = active.skip(1).toList();
  final shown = rest.take(ShortcutsConfig.deadlineRows).toList();
  return {
    "title": w.deadlines,
    "empty": w.deadlinesEmpty,
    "nearest": nearest == null ? null : _countdown(nearest),
    "rows": [
      for (final deadline in shown)
        {
          "label": deadline.title,
          "detail": _inDays(readDay(deadline.dueOn)),
          "urgent": daysFromToday(readDay(deadline.dueOn)) < 0,
        },
    ],
    "more": rest.isEmpty ? "" : w.moreDeadlines(n: rest.length),
    "open": links.deadlines,
  };
}

/// The nearest deadline as the "Terminy" widget draws it: a big value ("54"), its unit ("dni") and the title.
Map<String, Object?> _countdown(Deadline deadline) {
  final w = t.shortcuts.widgets;
  final days = daysFromToday(readDay(deadline.dueOn));
  final (value, unit) = switch (days) {
    0 => (w.dueToday, ""),
    < 0 => ("${-days}", w.daysLate(n: -days)),
    _ => ("$days", w.days(n: days)),
  };
  return {
    "value": value,
    "unit": unit,
    "label": deadline.title,
    "detail": _inDays(readDay(deadline.dueOn)),
    "urgent": days < 0,
  };
}

String _inDays(DateTime day) => switch (daysFromToday(day)) {
  < 0 => t.deadlines.overdue,
  0 => t.common.dates.today,
  final n => t.common.inDays(n: n),
};

({String label, String amount, bool settled}) _balance(List<Expense> expenses, HouseholdState household) {
  final b = t.today.balance;
  // Only złoty: expenses kept in a foreign currency are settled in it, apart from this balance.
  final balance = balanceA(zlotyExpenses(expenses), household.slotOf);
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
  return (label: label, amount: formatMoney(mine.abs()), settled: mine == 0);
}
