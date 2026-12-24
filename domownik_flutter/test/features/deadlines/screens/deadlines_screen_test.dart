import "package:clock/clock.dart";
import "package:domownik/features/deadlines/api/deadlines_repository.dart";
import "package:domownik/features/deadlines/api/done_deadlines_provider.dart";
import "package:domownik/features/deadlines/deadlines.dart";
import "package:domownik/features/deadlines/widgets/deadline_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik/providers/deadline_categories_provider.dart";
import "package:domownik/providers/pending_photo_provider.dart";
import "package:domownik/utils/deadline_categories.dart";
import "package:domownik/widgets/app_chip.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeDeadlines extends DeadlinesRepository {
  _FakeDeadlines(this.done);

  final List<String> done;

  @override
  Future<Deadline?> markDone(Deadline deadline) async {
    done.add(deadline.title);
    return null;
  }
}

/// Remembers what was put back.
class _PutBack extends DeadlinesRepository {
  final reopened = <String>[];

  @override
  Future<void> undoDone(Deadline deadline) async => reopened.add(deadline.title);
}

class _Photo extends PendingPhoto {
  @override
  PendingAttachment? build() => fakePhoto("polisa.jpg");
}

Deadline _deadline(String title, DateTime dueOn) => Deadline(
  title: title,
  type: DeadlineType.carInspection,
  dueOn: dueOn,
  repeat: DeadlineRepeat.yearly,
  createdAt: DateTime.utc(2026),
);

void main() {
  testWidgets("groups the timeline and deals with a deadline", (tester) async {
    usePhoneSize(tester);
    final done = <String>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        DeadlinesScreen(onBack: () {}),
        overrides: [
          ...widgetTestOverrides(),
          deadlinesRepositoryProvider.overrideWith(() => _FakeDeadlines(done)),
          activeDeadlinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                _deadline("Przegląd auta", DateTime.utc(2026, 12, 8)),
                _deadline("Paszport", DateTime.utc(2027, 6)),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spotText(t.deadlines.subtitle(n: 2)).existsOnce();
      spotText(t.deadlines.groups.week.toUpperCase()).existsOnce();
      spotText(t.deadlines.groups.later.toUpperCase()).existsOnce();
      spotText(t.deadlines.templates.title).existsOnce();

      await act.tap(spotText(t.deadlines.done));
      await tester.pumpAndSettle();
      expect(done, ["Przegląd auta"]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });

  testWidgets("overdue comes first, another year is on the date, a sheet deals with one due much later", (
    tester,
  ) async {
    final done = <String>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 23, 9)), () async {
      await pumpApp(
        tester,
        DeadlinesScreen(onBack: () {}),
        window: const Size(390, 1600),
        overrides: [
          ...widgetTestOverrides(),
          deadlinesRepositoryProvider.overrideWith(() => _FakeDeadlines(done)),
          activeDeadlinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                _deadline("Przegląd auta", DateTime.utc(2026, 12, 20)),
                _deadline("Paszport", DateTime.utc(2028, 1, 27)),
              ].lock,
            ),
          ),
          doneDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();

      spotText(t.deadlines.groups.overdue.toUpperCase()).existsOnce();
      spotText(t.deadlines.groups.week.toUpperCase()).doesNotExist();
      spotText("2028", whole: true).existsOnce();
      spotText("2026", whole: true).doesNotExist();
      spotText(t.deadlines.templates.radiators, whole: true).existsOnce();

      await act.tap(spotText("Paszport"));
      await tester.pumpAndSettle();
      final button = find.descendant(of: find.byType(DeadlineSheet), matching: find.text(t.deadlines.done));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(done, ["Paszport"]);
      expect(find.byType(DeadlineSheet), findsNothing);
      hideUndoSnackbar();
      await tester.pumpAndSettle();
    });
  });

  testWidgets("deadlines dealt with are folded, open with their sheet and can be put back", (tester) async {
    final repository = _PutBack();
    await withClock(Clock.fixed(DateTime(2026, 12, 23, 9)), () async {
      await pumpApp(
        tester,
        DeadlinesScreen(onBack: () {}),
        window: const Size(390, 1600),
        overrides: [
          ...widgetTestOverrides(),
          deadlinesRepositoryProvider.overrideWith(() => repository),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          doneDeadlinesProvider.overrideWith(
            (ref) => Stream.value(
              [_deadline("Przegląd auta", DateTime.utc(2026, 12, 20)).copyWith(doneAt: DateTime(2026, 12, 18, 10))]
                  .lock,
            ),
          ),
        ],
      );
      await tester.pump();
      spotText("Przegląd auta").doesNotExist();

      await act.tap(spotText(t.deadlines.doneCount(n: 1)));
      await tester.pumpAndSettle();
      spotText(t.deadlines.doneRow(due: "20 grudnia", done: "18 grudnia")).existsOnce();
      await act.tap(spotText("Przegląd auta"));
      await tester.pumpAndSettle();
      final button = find.text(t.deadlines.sheet.reopen);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(repository.reopened, ["Przegląd auta"]);
    });
  });

  testWidgets("opened from a policy photo: a new deadline with the type, the end date and the photo", (tester) async {
    usePhoneSize(tester);
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        DeadlinesScreen(onBack: () {}, scanOnOpen: true),
        overrides: [
          ...widgetTestOverrides(
            assistant: FakeAssistant(
              () => DocumentReading(type: DeadlineType.carInsurance, dueOn: DateTime.utc(2027, 1, 10)),
            ),
          ),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          deadlineCategoriesProvider.overrideWith(
            (ref) => Future.syncValue(resolveDeadlineCategories(const IListConst([]), const IListConst([]))),
          ),
          pendingPhotoProvider.overrideWith(_Photo.new),
        ],
      );
      await tester.pumpAndSettle();
      spotText(t.deadlines.sheet.newTitle).existsOnce();
      expect(find.text("10 stycznia 2027"), findsOneWidget);
      spotText(t.common.photo.filled(fields: "${t.deadlines.sheet.typeLabel}, ${t.deadlines.sheet.dueLabel}"))
          .existsOnce();
      expect(find.textContaining("polisa.jpg"), findsOneWidget);
    });
  });

  testWidgets("opened from an ID photo: its name, whose it is, and no repeating", (tester) async {
    usePhoneSize(tester);
    final assistant = FakeAssistant(
      () => DocumentReading(
        type: DeadlineType.idCard,
        title: "Dowód osobisty",
        dueOn: DateTime.utc(2031, 3, 25),
        person: "Ola",
      ),
    );
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        DeadlinesScreen(onBack: () {}, scanOnOpen: true),
        overrides: [
          ...widgetTestOverrides(assistant: assistant),
          activeDeadlinesProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          deadlineCategoriesProvider.overrideWith(
            (ref) => Future.syncValue(resolveDeadlineCategories(const IListConst([]), const IListConst([]))),
          ),
          pendingPhotoProvider.overrideWith(_Photo.new),
        ],
      );
      await tester.pumpAndSettle();
      expect(assistant.people.single, ["Szymon", "Ola"]);
      spotText("Dowód osobisty").existsAtLeastOnce();
      expect(find.text("25 marca 2031"), findsOneWidget);
      bool selected(String label) =>
          tester.widget<AppChip>(find.byWidgetPredicate((w) => w is AppChip && w.label == label)).selected;
      expect(selected("Ola"), isTrue);
      expect(selected(t.common.shared), isFalse);
      expect(selected(t.deadlines.repeat.once), isTrue);

      // A category that comes back every year changes it, until the person picks.
      Future<void> tapChip(String label) async {
        final chip = find.byWidgetPredicate((w) => w is AppChip && w.label == label);
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      await tapChip(t.common.deadlineTypes.carInspection);
      expect(selected(t.deadlines.repeat.yearly), isTrue);
      spotText("Dowód osobisty").existsAtLeastOnce();
      await tapChip(t.deadlines.repeat.everyTwoYears);
      await tapChip(t.common.deadlineTypes.idCard);
      expect(selected(t.deadlines.repeat.everyTwoYears), isTrue);
    });
  });
}
