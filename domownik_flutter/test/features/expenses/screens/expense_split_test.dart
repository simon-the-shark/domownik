import "package:clock/clock.dart";
import "package:domownik/features/expenses/api/exchange_rate_provider.dart";
import "package:domownik/features/expenses/api/expense_by_id_provider.dart";
import "package:domownik/features/expenses/api/expense_items_provider.dart";
import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik/features/expenses/api/split_schemes_provider.dart";
import "package:domownik/features/expenses/api/store_history_provider.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/features/expenses/widgets/line_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/category_ratios_provider.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

/// `items` is null when the saved receipt lines stay.
typedef _Saved = ({Expense expense, List<ExpenseItem>? items});

class _FakeWriter extends ExpensesWriter {
  _FakeWriter(this.saved);

  final List<_Saved> saved;

  @override
  Future<Expense> save(Expense expense, {required List<ExpenseItem>? items, Expense? before}) async {
    saved.add((expense: expense, items: items));
    return expense;
  }
}

final _id = UuidValue.fromString("0190d3a0-0000-7000-8000-000000000001");

Expense _expense(int amount, {SplitKind split = SplitKind.household, int? shareA, int? shareB, String? store}) =>
    Expense(
      id: _id,
      title: "Zakupy",
      store: store,
      amount: amount,
      currency: "PLN",
      category: ExpenseCategory.groceries,
      spentOn: DateTime.utc(2026, 12, 2),
      split: split,
      shareA: shareA ?? amount ~/ 2,
      shareB: shareB ?? amount - amount ~/ 2,
      createdAt: DateTime.utc(2026, 12, 2),
    );

/// The text field with this label.
Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is AppTextField && widget.label == label),
  matching: find.byType(EditableText),
);

String _text(WidgetTester tester, String label) => tester.widget<EditableText>(_field(label)).controller.text;

/// Opens a new expense, or `edited` with its receipt lines.
Future<List<_Saved>> _open(WidgetTester tester, {Expense? edited, List<ExpenseItem> items = const []}) async {
  usePhoneSize(tester);
  final saved = <_Saved>[];
  await pumpApp(
    tester,
    ExpenseEditScreen(id: edited?.id, store: null, scanOnOpen: false, onDone: () {}),
    overrides: [
      ...widgetTestOverrides(),
      expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
      expenseByIdProvider(_id).overrideWith((ref) => Future.syncValue(edited)),
      expenseItemsProvider(_id).overrideWith((ref) => Future.syncValue(items)),
      monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
      storeHistoryProvider.overrideWith(
        (ref) => Future.syncValue([_expense(100, split: SplitKind.onlyA, store: "Rossmann")].lock),
      ),
      categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
      splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
      exchangeRateProvider(
        "EUR",
        DateTime(2026, 12, 5),
      ).overrideWith((ref) => ExchangeRate(currency: "EUR", rate: 4.2512, effectiveOn: DateTime.utc(2026, 12, 4))),
    ],
  );
  await tester.pumpAndSettle();
  return saved;
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  final edit = t.expenses.edit;
  final forSzymon = edit.amountFor(name: "Szymon");
  final forOla = edit.amountFor(name: "Ola");

  void test(String description, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(description, (tester) => withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () => body(tester)));

  test("typed amounts: one person's amount, the other one takes the rest", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "100");
    await _tap(tester, edit.splitCustom);
    await _tap(tester, edit.splitByAmounts);
    spotText(edit.amountsHint).existsOnce();
    // Nothing typed yet: nothing to save.
    await _tap(tester, edit.save);
    expect(saved, isEmpty);

    await _type(tester, forOla, "33,33");
    spotText(edit.share(name: "Szymon", amount: "66,67 zł")).existsOnce();
    spotText(t.expenses.ratios.saveScheme).doesNotExist();
    await _tap(tester, edit.save);
    final expense = saved.single.expense;
    expect((expense.split, expense.amount), (SplitKind.custom, 10000));
    expect((expense.shareA, expense.shareB), (6667, 3333));
  });

  test("typed amounts: what is left of the two is for someone else; too much does not save", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "100");
    await _tap(tester, edit.splitCustom);
    await _tap(tester, edit.splitByAmounts);
    await _type(tester, forSzymon, "60");
    await _type(tester, forOla, "45");
    spotText(edit.amountsTooMuch(amount: "5,00 zł")).existsOnce();
    await _tap(tester, edit.save);
    expect(saved, isEmpty);

    await _type(tester, forOla, "25,50");
    spotText(edit.amountsRest(amount: "14,50 zł")).existsOnce();
    spotText(edit.othersShare(amount: "14,50 zł")).existsOnce();
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (6000, 2550));
  });

  test("a part for someone else: only the rest is split", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "100");
    await _type(tester, edit.othersLabel, "120");
    spotText(edit.othersTooMuch(amount: "20,00 zł")).existsOnce();
    await _tap(tester, edit.save);
    expect(saved, isEmpty);

    await _type(tester, edit.othersLabel, "20,01");
    spotText(edit.othersShare(amount: "20,01 zł")).existsOnce();
    await _tap(tester, edit.save);
    final expense = saved.single.expense;
    expect((expense.split, expense.amount), (SplitKind.household, 10000));
    // 60/40 of 79,99 zł.
    expect(expense.shareA + expense.shareB, 7999);
    expect(expense.shareA, closeTo(4799, 1));
  });

  test("a receipt line for someone else is in nobody's share", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "120");
    await _tap(tester, edit.splitItems);
    await _tap(tester, t.expenses.lines.add);
    final fields = find.descendant(of: find.byType(LineSheet), matching: find.byType(EditableText));
    await tester.enterText(fields.at(0), "Kwiaty dla mamy");
    await tester.enterText(fields.at(1), "20");
    await _tap(tester, t.common.save);
    await _tap(tester, t.expenses.lines.others);
    spotText(edit.othersShare(amount: "20,00 zł")).existsOnce();
    await _tap(tester, edit.save);
    final (:expense, :items) = saved.single;
    expect((expense.shareA, expense.shareB), (6000, 4000));
    expect((items!.single.split, items.single.shareA, items.single.shareB), (SplitKind.custom, 0, 0));
  });

  test("a line for someone else is still theirs when the expense is opened again", (tester) async {
    final saved = await _open(
      tester,
      edited: _expense(12000, split: SplitKind.items, shareA: 6000, shareB: 4000),
      items: [
        ExpenseItem(
          expenseId: _id,
          name: "Kwiaty",
          amount: 2000,
          discount: 0,
          split: SplitKind.custom,
          shareA: 0,
          shareB: 0,
          position: 0,
        ),
      ],
    );
    spotText(edit.othersShare(amount: "20,00 zł")).existsOnce();
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (6000, 4000));
  });

  test("opened again, typed amounts are there to correct", (tester) async {
    final saved = await _open(tester, edited: _expense(10000, split: SplitKind.custom, shareA: 6667, shareB: 2000));
    expect((_text(tester, forSzymon), _text(tester, forOla)), ("66,67", "20,00"));
    spotText(edit.amountsRest(amount: "13,33 zł")).existsOnce();
    await _type(tester, forOla, "");
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (6667, 3333));
  });

  test("opened again, a percent split keeps its percent and the part for someone else", (tester) async {
    final saved = await _open(tester, edited: _expense(10000, split: SplitKind.custom, shareA: 5600, shareB: 2400));
    expect(_text(tester, edit.othersLabel), "20,00");
    expect(find.textContaining(edit.customShare(name: "Szymon", percent: 70)), findsOneWidget);
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (5600, 2400));
  });

  test("a mistake left in a field that is no longer shown does not block saving", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "100");
    await _tap(tester, edit.splitCustom);
    await _tap(tester, edit.splitByAmounts);
    await _type(tester, forOla, "abc");
    await _tap(tester, edit.save);
    expect(saved, isEmpty);
    await _tap(tester, edit.splitOnly(name: "Ola"));
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (0, 10000));
  });

  test("a split picked by hand stays when the store has a usual one", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "100");
    await _tap(tester, edit.splitCustom);
    await _tap(tester, edit.splitByAmounts);
    await _type(tester, forOla, "10");
    await _type(tester, edit.storeLabel, "Rossmann");
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (9000, 1000));
  });

  test("amounts in euro are typed in euro and saved converted, adding up to the whole", (tester) async {
    final saved = await _open(tester);
    await _type(tester, edit.amountLabel, "10");
    await _tap(tester, "PLN");
    await _tap(tester, "EUR");
    await _tap(tester, edit.splitCustom);
    await _tap(tester, edit.splitByAmounts);
    await _type(tester, forSzymon, "3,33");
    await _tap(tester, edit.save);
    final expense = saved.single.expense;
    expect((expense.amount, expense.originalAmount), (4251, 1000));
    expect((expense.shareA, expense.shareB), (1416, 4251 - 1416));
  });

  // The household splits 60/40 now, `_expense` was saved 50/50.
  test("a change of the title leaves an older expense split as it was", (tester) async {
    final saved = await _open(tester, edited: _expense(10000));
    await _type(tester, edit.titleLabel, "Zakupy na święta");
    await _tap(tester, edit.save);
    expect(saved.single.expense.title, "Zakupy na święta");
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (5000, 5000));
    expect(saved.single.items, isNull);
  });

  test("another amount of an older expense is split by the ratio it was saved with", (tester) async {
    final saved = await _open(tester, edited: _expense(10000));
    await _type(tester, edit.amountLabel, "200");
    await _tap(tester, edit.save);
    expect((saved.single.expense.shareA, saved.single.expense.shareB), (10000, 10000));
  });

  test("a note of a converted expense is saved offline, with the amount from back then", (tester) async {
    // No rate for this day: asking the server fails.
    final expense = _expense(4251).copyWith(currency: "EUR", originalAmount: 1000);
    final saved = await _open(tester, edited: expense);
    spotText(t.expenses.currency.saved(amount: "42,51 zł")).existsOnce();
    await _type(tester, edit.notesLabel, "z wyjazdu");
    await _tap(tester, edit.save);
    final row = saved.single.expense;
    expect((row.amount, row.originalAmount, row.shareA, row.shareB), (4251, 1000, 2125, 2126));
    expect(row.notes, "z wyjazdu");
  });
}
