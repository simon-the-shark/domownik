import "package:clock/clock.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik/providers/medicines_provider.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/providers/month_settlement_provider.dart";
import "package:domownik/providers/settlement_correction_provider.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik/utils/money.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik/widgets/person_avatar.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/rendering.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the next deadline and opens modules", (tester) async {
    usePhoneSize(tester);
    var recipes = 0;
    var deadlines = 0;
    var medicine = 0;
    var camera = 0;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        TodayScreen(
          onOpenRecipes: () => recipes++,
          onOpenDeadlines: () => deadlines++,
          onOpenMedicine: () => medicine++,
          onOpenShopping: () {},
          onOpenSettlement: () {},
          onOpenReport: () {},
          onOpenSearch: () {},
          onCamera: () => camera++,
          calendarSlot: const Text("calendar slot"),
          tripSlot: const SizedBox.shrink(),
          apartmentSlot: const SizedBox.shrink(),
          notesSlot: const SizedBox.shrink(),
        ),
        overrides: [
          ...widgetTestOverrides(),
          medicinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                Medicine(
                  name: "Sensory",
                  kind: MedicineKind.diabetes,
                  nextPurchaseOn: DateTime.utc(2026, 12, 14),
                  createdAt: DateTime.utc(2026),
                ),
                Medicine(
                  name: "Ibuprofen",
                  kind: MedicineKind.medicine,
                  expiresOn: DateTime.utc(2026, 11),
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
          activeDeadlinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                Deadline(
                  title: "Przegląd auta",
                  type: DeadlineType.carInspection,
                  dueOn: DateTime.utc(2026, 12, 8),
                  repeat: DeadlineRepeat.yearly,
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spot<TodayScreen>().spotText(t.today.title).existsOnce();
      // The buttons leave the title enough room on a phone: it stays on one line.
      final title = tester.renderObject<RenderParagraph>(find.text(t.today.title).first);
      expect(title.size.height, title.getMaxIntrinsicHeight(double.infinity));
      spotText("8 grudnia").existsOnce();
      spotText(t.common.inDays(n: 3)).existsOnce();
      spotText("calendar slot").existsOnce();
      await act.tap(spotText(t.today.modules.recipes));
      await act.tap(spotText("Przegląd auta"));
      spotText(t.today.modules.medicinePurchase(when: t.common.inDays(n: 9))).existsOnce();
      spotText(t.today.modules.medicineExpired(n: 1)).existsOnce();
      await act.tap(spotText("Sensory"));
      await act.tap(spot<AppIconButton>().withChild(spotIcon(AppIcons.camera)));
      expect((recipes, deadlines, medicine, camera), (1, 1, 1, 1));
    });
  });

  testWidgets("a person who left is not on the screen: no avatar, no balance with them", (tester) async {
    usePhoneSize(tester);
    final state = fixtureHouseholdState();
    final expenses = [
      Expense(
        title: "Zakupy",
        amount: 10000,
        currency: "PLN",
        category: ExpenseCategory.groceries,
        spentOn: DateTime.utc(2026, 12, 4),
        payerId: state.partner!.id,
        split: SplitKind.household,
        shareA: 6000,
        shareB: 4000,
        createdAt: DateTime.utc(2026, 12, 4),
      ),
      // Kept in euros: settled apart, so not in the balance in złoty.
      Expense(
        title: "Obiad",
        amount: 5000,
        currency: "EUR",
        category: ExpenseCategory.eatingOut,
        spentOn: DateTime.utc(2026, 12, 4),
        payerId: state.partner!.id,
        split: SplitKind.household,
        shareA: 3000,
        shareB: 2000,
        createdAt: DateTime.utc(2026, 12, 4),
      ),
    ].lock;
    Future<void> pump(HouseholdState household) => pumpApp(
      tester,
      TodayScreen(
        onOpenRecipes: () {},
        onOpenDeadlines: () {},
        onOpenMedicine: () {},
        onOpenShopping: () {},
        onOpenSettlement: () {},
        onOpenReport: () {},
        onOpenSearch: () {},
        onCamera: () {},
        calendarSlot: const SizedBox.shrink(),
        tripSlot: const SizedBox.shrink(),
        apartmentSlot: const SizedBox.shrink(),
        notesSlot: const SizedBox.shrink(),
      ),
      overrides: [
        ...widgetTestOverrides(household: (ref) => Stream.value(household)),
        monthExpensesProvider.overrideWith((ref, _) => Stream.value(expenses)),
        monthSettlementProvider.overrideWith((ref, _) => Stream.value(null)),
        settlementCorrectionProvider.overrideWith((ref, _) => Stream.value(0)),
      ],
    );
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pump(state);
      await tester.pump();
      spot<PersonAvatarPair>().existsOnce();
      spotText(t.today.balance.youOwe(name: "Ola")).existsOnce();
      expect(find.text(formatMoney(6000)), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(
        HouseholdState.of(
          userId: state.userId,
          household: state.household,
          all: [
            state.me!,
            state.partner!.copyWith(leftAt: DateTime.utc(2026, 12, 5)),
          ],
        ),
      );
      await tester.pump();
      spot<PersonAvatarPair>().doesNotExist();
      expect(find.textContaining("Ola"), findsNothing);
      expect(find.text(formatMoney(6000)), findsNothing);
    });
  });
}
