import "dart:typed_data";

import "package:clock/clock.dart";
import "package:domownik/config/motion_config.dart";
import "package:domownik/core/text_scanner.dart";
import "package:domownik/features/expenses/api/exchange_rate_provider.dart";
import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik/features/expenses/api/split_schemes_provider.dart";
import "package:domownik/features/expenses/api/store_history_provider.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/features/expenses/widgets/line_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/models/scanned_photo.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/providers/category_ratios_provider.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/utils/money.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/fake_local_ai.dart";
import "../../../testing/pump_app.dart";

class _FakeWriter extends ExpensesWriter {
  _FakeWriter(this.saved, [List<List<ExpenseItem>>? savedItems]) : savedItems = savedItems ?? [];

  final List<Expense> saved;
  final List<List<ExpenseItem>> savedItems;

  @override
  Future<Expense> save(Expense expense, {required List<ExpenseItem> items}) async {
    saved.add(expense);
    savedItems.add(items);
    return expense;
  }
}

/// Gives a saved expense an id, as the real writer does, so its files are stored.
class _SavingWriter extends _FakeWriter {
  _SavingWriter(super.saved);

  @override
  Future<Expense> save(Expense expense, {required List<ExpenseItem> items}) async =>
      (await super.save(expense, items: items)).copyWith(id: const Uuid().v7obj());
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

class _FakeScanner extends TextScanner {
  @override
  bool get isSupported => true;

  @override
  Future<ScannedPhoto?> scan(ScanSource source) async => (
    text: "Lidl sp. z o.o.\n2026-12-04\nSUMA PLN 23,10",
    file: PendingAttachment(fileName: "paragon.jpg", mimeType: "image/jpeg", bytes: Uint8List(1)),
  );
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
      await tester.pump();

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

  testWidgets("opened from the camera button, the receipt photo fills amount, store and date and is attached", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final attached = <PendingAttachment>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: null, scanOnOpen: true, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(),
          textScannerProvider.overrideWithValue(_FakeScanner()),
          expensesWriterProvider.overrideWith(() => _SavingWriter(saved)),
          attachmentWriterProvider.overrideWith(() => _FakeAttachments(attached)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
          splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pumpAndSettle();
      spotText(t.expenses.scan.check).existsOnce();
      expect(find.textContaining("paragon.jpg"), findsOneWidget);

      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();
      final expense = saved.single;
      expect((expense.amount, expense.store, expense.spentOn), (2310, "Lidl", DateTime.utc(2026, 12, 4)));
      expect(attached.map((file) => file.fileName), ["paragon.jpg"]);
      await tester.pump(MotionConfig.undoVisible * 2);
    });
  });

  testWidgets("the on-device assistant's different total is offered next to the receipt's, which stays picked", (
    tester,
  ) async {
    usePhoneSize(tester);
    final saved = <Expense>[];
    final ai = FakeLocalAi(ready: true, answer: (_) => {"store": "LIDL", "total": "32.10", "date": "2026-12-04"});
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        ExpenseEditScreen(id: null, store: null, scanOnOpen: true, onDone: () {}),
        overrides: [
          ...widgetTestOverrides(ai: ai),
          textScannerProvider.overrideWithValue(_FakeScanner()),
          expensesWriterProvider.overrideWith(() => _FakeWriter(saved)),
          monthExpensesProvider("2026-12").overrideWith((ref) => Stream.value(const IListConst([]))),
          storeHistoryProvider.overrideWith((ref) => Future.syncValue(const IListConst([]))),
          categoryRatiosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
          splitSchemesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pumpAndSettle();
      expect(ai.photos.single, isNotNull);
      spotText(t.common.ai.conflict(field: t.expenses.edit.amountLabel)).existsOnce();
      spotText(t.common.ai.confirmed(fields: "${t.expenses.edit.storeLabel}, ${t.expenses.edit.dateLabel}"))
          .existsOnce();

      await act.tap(spotText(t.common.ai.fromAi(value: formatMoney(3210))));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.expenses.edit.save));
      await tester.pumpAndSettle();
      await act.tap(spotText(t.expenses.edit.save));
      await tester.pump();
      expect((saved.single.amount, saved.single.store), (3210, "Lidl"));
      await tester.pump(MotionConfig.undoVisible * 2);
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
