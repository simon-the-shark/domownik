import "package:domownik/models/person_tone.dart";
import "package:domownik/theme/app_colors.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_card.dart";
import "package:domownik/widgets/app_checkbox.dart";
import "package:domownik/widgets/app_chip.dart";
import "package:domownik/widgets/app_sheet.dart";
import "package:domownik/widgets/app_tab_bar.dart";
import "package:domownik/widgets/date_chip_field.dart";
import "package:domownik/widgets/module_tile.dart";
import "package:domownik/widgets/module_tone.dart";
import "package:domownik/widgets/oczko.dart";
import "package:domownik/widgets/person_avatar.dart";
import "package:domownik/widgets/status_badge.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:flutter/rendering.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      testWidgets("AppButton calls onPressed and shows its label", (tester) async {
        var pressed = 0;
        await pumpApp(
          tester,
          Center(
            child: AppButton(label: "Zapisz", onPressed: () => pressed++),
          ),
          brightness: brightness,
        );
        spot<AppButton>().spotText("Zapisz").existsOnce();
        await act.tap(spot<AppButton>());
        expect(pressed, 1);
      });

      testWidgets("a label too long for the button wraps instead of being cut", (tester) async {
        await pumpApp(
          tester,
          Center(
            child: SizedBox(
              width: 340,
              child: AppButton(label: "Wyczyść odhaczone pozycje", expand: true, onPressed: () {}),
            ),
          ),
          brightness: brightness,
        );
        final label = tester.renderObject<RenderParagraph>(find.text("Wyczyść odhaczone pozycje"));
        expect(label.didExceedMaxLines, isFalse);
        expect(label.size.height, greaterThan(label.getMaxIntrinsicHeight(double.infinity)));
        expect(tester.takeException(), isNull);
      });

      testWidgets("disabled AppButton ignores taps", (tester) async {
        await pumpApp(
          tester,
          const Center(child: AppButton(label: "Zapisz", onPressed: null)),
          brightness: brightness,
        );
        await act.tap(spot<AppButton>());
        spot<AppButton>().existsOnce();
      });

      testWidgets("AppCheckbox toggles", (tester) async {
        bool? value;
        await pumpApp(
          tester,
          Center(
            child: AppCheckbox(value: false, onChanged: (v) => value = v, semanticLabel: "Mleko"),
          ),
          brightness: brightness,
        );
        await act.tap(spot<AppCheckbox>());
        expect(value, isTrue);
      });

      testWidgets("ModuleTile shows title, status and badge", (tester) async {
        var taps = 0;
        await pumpApp(
          tester,
          SizedBox(
            width: 200,
            child: ModuleTile(
              tone: ModuleTone.deadlines,
              icon: AppIcons.shieldCheck,
              title: "OC auta",
              status: "kończy się",
              badge: const StatusBadge(label: "za 7 dni", tone: StatusTone.warning),
              onTap: () => taps++,
            ),
          ),
          brightness: brightness,
        );
        spot<ModuleTile>().spotText("OC auta").existsOnce();
        spot<StatusBadge>().spotText("za 7 dni").existsOnce();
        await act.tap(spot<ModuleTile>());
        expect(taps, 1);
      });

      testWidgets("AppTabBar reports the selected index", (tester) async {
        int? selected;
        await pumpApp(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: AppTabBar(
              items: const [
                (icon: AppIcons.house, activeIcon: AppIcons.houseFill, label: "Dziś"),
                (icon: AppIcons.basket, activeIcon: AppIcons.basketFill, label: "Zakupy"),
              ],
              currentIndex: 0,
              onSelect: (i) => selected = i,
            ),
          ),
          brightness: brightness,
        );
        await act.tap(spotText("Zakupy"));
        expect(selected, 1);
      });

      testWidgets("avatars, card, sheet and oczko render", (tester) async {
        await pumpApp(
          tester,
          Column(
            children: [
              const PersonAvatar(tone: PersonTone.b, initial: "O"),
              PersonAvatarPair(initialA: "S", initialB: "O", ringColor: AppColors.light.surface),
              const PersonDot(tone: PersonTone.a),
              const AppCard(child: Text("Karta")),
              const Oczko(size: 40),
              const AppSheet(title: "Tytuł", child: Text("Treść")),
            ],
          ),
          brightness: brightness,
        );
        spotText("O").existsAtLeastOnce();
        spotText("Karta").existsOnce();
        spotText("Tytuł").existsOnce();
        spot<Oczko>().existsOnce();
      });
    });
  }

  testWidgets("showUndoSnackbar shows Cofnij, undoes and hides after 5 s", (tester) async {
    var undone = 0;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppButton(
          label: "Usuń",
          onPressed: () => showUndoSnackbar(context, message: "Usunięto „Mleko”", onUndo: () => undone++),
        ),
      ),
    );
    await act.tap(spot<AppButton>());
    await tester.pumpAndSettle();
    spot<UndoSnackbar>().spotText("Usunięto „Mleko”").existsOnce();
    await act.tap(spotText("Cofnij"));
    expect(undone, 1);
    spot<UndoSnackbar>().doesNotExist();

    await act.tap(spot<AppButton>());
    await tester.pump(const Duration(seconds: 6));
    spot<UndoSnackbar>().doesNotExist();
  });

  testWidgets("a screen reader hears each text of a chip and a tile once", (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      Column(
        children: [
          AppChip(label: "Wspólne", selected: true, onTap: () {}),
          ModuleTile(
            tone: ModuleTone.medicine,
            icon: AppIcons.drop,
            title: "Sensory",
            status: "wykup jutro",
            badge: const StatusBadge(label: "1 po terminie", tone: StatusTone.danger),
            onTap: () {},
          ),
        ],
      ),
    );
    expect(tester.getSemantics(find.byType(AppChip)).label, "Wspólne");
    expect(tester.getSemantics(find.byType(ModuleTile)).label, "Sensory\nwykup jutro\n1 po terminie");
    handle.dispose();
  });

  testWidgets("a day that can't be changed is not announced as a button", (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, DateChipField(label: "Od", day: DateTime(2026, 12, 5), onChanged: null));
    expect(tester.getSemantics(find.byType(AppChip)).flagsCollection.isButton, isFalse);
    handle.dispose();
  });

  test("AppColors lerp keeps the endpoints", () {
    expect(AppColors.light.lerp(AppColors.dark, 0).bg, AppColors.light.bg);
    expect(AppColors.light.lerp(AppColors.dark, 1).bg, AppColors.dark.bg);
  });
}
