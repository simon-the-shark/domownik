import "dart:async";

import "package:clock/clock.dart";
import "package:domownik/core/photo_taker.dart";
import "package:domownik/features/expenses/api/exchange_rate_provider.dart";
import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik/features/expenses/api/split_schemes_provider.dart";
import "package:domownik/features/expenses/api/store_history_provider.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/features/expenses/widgets/line_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/providers/category_ratios_provider.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeWriter extends ExpensesWriter {
  _FakeWriter(this.saved, [List<List<ExpenseItem>>? savedItems]) : savedItems = savedItems ?? [];

  final List<Expense> saved;
  final List<List<ExpenseItem>> savedItems;

  @override
  Future<Expense> save(Expense expense, {required List<ExpenseItem>? items, Expense? before}) async {
    saved.add(expense);
    savedItems.add(items ?? const []);
    return expense;
  }
}

/// Gives a saved expense an id, as the real writer does, so its files are stored.
class _SavingWriter extends _FakeWriter {
  _SavingWriter(super.saved);

  @override
  Future<Expense> save(Expense expense, {required List<ExpenseItem>? items, Expense? before}) async =>
      (await super.save(expense, items: items, before: before)).copyWith(id: const Uuid().v7obj());
}

class _FakeAttachments extends AttachmentWriter {
  _FakeAttachments(this.added);

  final List<PendingAttachment> added;

  @override
  Future<void> addPending({
    required AttachmentOwner kind,
    required UuidValue ownerId,
    required List<PendingAttachment> pending,
  }) async => added.addAll(pending);
}

void main() {
  testWidgets("a new expense gets the store's usual category and an exact split", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    var done = 0;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Rossmann", scanOnOpen: false, onDone: () => done++),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith(
            (ref) => Future.syncValue(
              [
                Expense(
                  title: "Rossmann",
                  store: "Rossmann",
                  amount: 100,
                  currency: "PLN",
                  category: ExpenseCategory.cosmetics,
                  spentOn: DateTime.utc(2026, 11),
                  split: SplitKind.household,
                  shareA: 50,
                  shareB: 50,
                  createdAt: DateTime.utc(2026, 11),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      await tester.enterText(find.byType(EditableText).first, "10,01");
      await tester.pump();
      spotText(t.expenses.edit.suggested).existsOnce();
      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      expect(done, 1);
      final expense = saved.single;
      expect(expense.title, "Rossmann");
      expect(expense.category, ExpenseCategory.cosmetics);
      expect(expense.amount, 1001);
      expect(expense.shareA + expense.shareB, 1001);
      expect(expense.spentOn, DateTime.utc(2026, 12, 5));
    });
  });

  testWidgets("a household that loads later still makes the signed-in person the payer", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final household = StreamController<HouseholdState>();
    addTearDown(household.close);
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: null, scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(household: (ref) => household.stream),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
        ],
      );
      await tester.pump();
      expect(find.byType(EditableText), findsNothing);

      final state = fixtureHouseholdState();
      household.add(state);
      await tester.pump();
      await tester.pump();
      await tester.enterText(find.byType(EditableText).first, "10");
      await tester.pump();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      expect(saved.single.payerId, state.me!.id);
      expect((saved.single.shareA, saved.single.shareB), (600, 400));
    });
  });

  testWidgets("a saved scheme for the store fills the split; a category exception sets the shared ratio", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Rossmann", scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value({ExpenseCategory.cosmetics: 5000}.lock)),
          splitSchemesProvider.overrideWith(
            (ref) => Stream.value(
              [
                SplitScheme(
                  name: "Kosmetyki osobno",
                  store: "rossmann",
                  split: SplitKind.onlyB,
                  category: ExpenseCategory.cosmetics,
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      spotText(t.expenses.ratios.schemeApplied(name: "Kosmetyki osobno")).existsOnce();
      spotText(t.expenses.edit.splitShared(ratio: "50/50")).existsOnce();
      await tester.enterText(find.byType(EditableText).first, "20");
      await tester.pump();
      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      final expense = saved.single;
      expect(expense.split, SplitKind.onlyB);
      expect(expense.category, ExpenseCategory.cosmetics);
      expect((expense.shareA, expense.shareB), (0, 2000));
    });
  });

  testWidgets("split per line: a cream only for one person, the rest of the receipt shared", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final items = <List<ExpenseItem>>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: null, scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved, items)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
          splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();

      await tester.enterText(find.byType(EditableText).first, "120");
      await tester.ensureVisible(find.text(t.expenses.edit.splitItems));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.splitItems));
      await tester.pump();
      await tester.ensureVisible(find.text(t.expenses.lines.add));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.lines.add));
      await tester.pumpAndSettle();

      final fields = find.descendant(of: find.byType(LineSheet), matching: find.byType(EditableText));
      await tester.enterText(fields.at(0), "Krem");
      await tester.enterText(fields.at(1), "35");
      await tester.enterText(fields.at(2), "5");
      await tester.pump();
      await tester.tap(find.text(t.common.save).last);
      await tester.pumpAndSettle();

      spotText("Krem").existsOnce();
      spotText(t.expenses.lines.discount(amount: "5,00 zł")).existsOnce();
      // The line's own chips come last: payer, split, then "Wspólne / Szymon / Ola" of the line.
      await tester.ensureVisible(find.text("Ola").last);
      await tester.pumpAndSettle();
      await tester.tap(find.text("Ola").last);
      await tester.pump();

      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();

      final expense = saved.single;
      expect(expense.split, SplitKind.items);
      expect(expense.amount, 12000);
      final line = items.single.single;
      expect((line.name, line.amount, line.discount), ("Krem", 3000, 500));
      expect(line.split, SplitKind.onlyB);
      expect((expense.shareA, expense.shareB), (5400, 6600));
    });
  });

  /// Opens a new expense from the camera button, with the receipt `answer` gives.
  Future<void> openFromCamera(
    WidgetTester tester, {
    required FutureOr<Object?> Function() answer,
    required List<Expense> saved,
    List<PendingAttachment>? attached,
  }) => pumpApp(
    tester,
    ExpenseEditScreen(id: null, store: null, scanOnOpen: true, onDone: () {}),
    overrides: [
      ...widgetTestOverrides(assistant: FakeAssistant(answer)),
      photoTakerProvider.overrideWithValue(FakePhotoTaker("paragon.jpg")),
      expensesWriterProvider.overrideWith(() => _SavingWriter(saved)),
      attachmentWriterProvider.overrideWith(() => _FakeAttachments(attached ?? [])),
      monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
      storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
      categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
      splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
    ],
  );

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text(t.expenses.edit.save));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.expenses.edit.save));
    await tester.pump();
  }

  testWidgets("opened from the camera button, the receipt photo fills amount, store, date and category", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final attached = <PendingAttachment>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await openFromCamera(
        tester,
        saved: saved,
        attached: attached,
        answer: () => ReceiptReading(
          store: "Lidl",
          total: 2310,
          currency: "PLN",
          boughtOn: DateTime.utc(2026, 12, 4),
          category: ExpenseCategory.home,
        ),
      );
      await tester.pumpAndSettle();
      final edit = t.expenses.edit;
      spotText(
        t.common.photo.filled(
          fields: "${edit.amountLabel}, ${edit.storeLabel}, ${edit.dateLabel}, ${edit.categoryLabel}",
        ),
      ).existsOnce();
      expect(find.textContaining("paragon.jpg"), findsOneWidget);

      await save(tester);
      final expense = saved.single;
      expect(
        (expense.amount, expense.store, expense.spentOn, expense.category),
        (2310, "Lidl", DateTime.utc(2026, 12, 4), ExpenseCategory.home),
      );
      expect(attached.map((file) => file.fileName), ["paragon.jpg"]);
    });
  });

  testWidgets("the form works while the photo is read, and what was typed meanwhile stays", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final answer = Completer<ReceiptReading>();
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await openFromCamera(tester, saved: saved, answer: () => answer.future);
      await tester.pumpAndSettle();
      spotText(t.common.photo.reading).existsOnce();
      await tester.enterText(find.byType(EditableText).first, "19,99");
      await tester.pump();
      answer.complete(ReceiptReading(store: "Lidl", total: 2310));
      await tester.pumpAndSettle();
      spotText(t.common.photo.filled(fields: t.expenses.edit.storeLabel)).existsOnce();

      await save(tester);
      expect((saved.single.amount, saved.single.store), (1999, "Lidl"));
    });
  });

  testWidgets("offline the photo is kept and the form is filled by hand; trying again reads it", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final attached = <PendingAttachment>[];
    var online = false;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await openFromCamera(
        tester,
        saved: saved,
        attached: attached,
        answer: () => online ? ReceiptReading(total: 2310) : throw const ServerpodClientNetworkException("offline"),
      );
      await tester.pumpAndSettle();
      spotText(t.common.photo.offline).existsOnce();
      expect(find.textContaining("paragon.jpg"), findsOneWidget);

      online = true;
      await act.tap(spotText(t.common.photo.retry));
      await tester.pumpAndSettle();
      spotText(t.common.photo.filled(fields: t.expenses.edit.amountLabel)).existsOnce();
      await save(tester);
      expect(saved.single.amount, 2310);
      expect(attached, hasLength(1));
    });
  });

  testWidgets("an expense in euro is saved in złoty at the NBP rate of its day, with the original amount", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Spar", scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          exchangeRateProvider(
            "EUR",
            DateTime(2026, 12, 5),
          ).overrideWith((ref) => ExchangeRate(currency: "EUR", rate: 4.2512, effectiveOn: DateTime.utc(2026, 12, 4))),
        ],
      );
      await tester.pump();
      await tester.enterText(find.byType(EditableText).first, "10,00");
      await act.tap(spotText("PLN"));
      await tester.pumpAndSettle();
      await act.tap(spotText("EUR"));
      await tester.pumpAndSettle();
      spotText(t.expenses.currency.converted(amount: "42,51 zł", rate: "4,2512", day: "4 grudnia")).existsOnce();

      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();
      final expense = saved.single;
      expect((expense.amount, expense.originalAmount, expense.currency), (4251, 1000, "EUR"));
      expect(expense.shareA + expense.shareB, 4251);
    });
  });

  testWidgets("saving a converted amount without the rate says why, and the rate can be asked for again", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    var online = false;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Spar", scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          exchangeRateProvider("EUR", DateTime(2026, 12, 5)).overrideWith(
            (ref) => online
                ? ExchangeRate(currency: "EUR", rate: 4.2512, effectiveOn: DateTime.utc(2026, 12, 4))
                : throw const ServerpodClientNetworkException("offline"),
          ),
        ],
      );
      await tester.pump();
      await tester.enterText(find.byType(EditableText).first, "10,00");
      await act.tap(spotText("PLN"));
      await tester.pumpAndSettle();
      await act.tap(spotText("EUR"));
      await tester.pump(const Duration(seconds: 1));
      spotText(t.expenses.edit.amountIn(currency: "EUR")).existsOnce();
      await tester.tap(find.text(t.expenses.edit.save));
      await tester.pump(const Duration(seconds: 1));
      expect(saved, isEmpty);
      spotText(t.expenses.currency.needsRate).existsOnce();

      online = true;
      await tester.tap(find.text(t.expenses.currency.retry));
      // Until the message at the bottom is gone.
      await tester.pumpAndSettle(const Duration(seconds: 10));
      await tester.tap(find.text(t.expenses.edit.save));
      await tester.pump();
      expect(saved.single.amount, 4251);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    });
  });

  testWidgets("an expense in euro kept without converting is saved in euro, offline too", (tester) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: "Spar", scanOnOpen: false, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          // No NBP rate (offline): only converting needs it.
          exchangeRateProvider("EUR", DateTime(2026, 12, 5)).overrideWith((ref) => Future.error(Exception("offline"))),
        ],
      );
      await tester.pump();
      await tester.enterText(find.byType(EditableText).first, "10,00");
      await act.tap(spotText("PLN"));
      await tester.pumpAndSettle();
      await act.tap(spotText("EUR"));
      await tester.pumpAndSettle();
      await act.tap(spot<AppCheckbox>());
      await tester.pumpAndSettle();
      spotText(t.expenses.currency.kept(currency: "EUR")).existsOnce();

      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();
      final expense = saved.single;
      expect((expense.amount, expense.originalAmount, expense.currency), (1000, null, "EUR"));
      expect(expense.shareA + expense.shareB, 1000);
    });
  });
}
