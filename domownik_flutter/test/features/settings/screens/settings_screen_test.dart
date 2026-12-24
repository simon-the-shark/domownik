import "package:domownik/config/about_config.dart";
import "package:domownik/core/haptics.dart";
import "package:domownik/core/photo_taker.dart";
import "package:domownik/features/settings/settings.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/account_provider.dart";
import "package:domownik/providers/app_version_provider.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/settings_provider.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik_client/domownik_client.dart" show Member;
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;
import "package:shared_preferences/shared_preferences.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _version = appVersionProvider.overrideWith((ref) => Future.syncValue((version: "0.1.2", build: "3")));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets("shows the household, connections and board mode; changes the theme", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      SettingsScreen(
        onBack: () => opened.add("back"),
        onOpenRatios: () => opened.add("ratios"),
        onOpenBoard: () => opened.add("board"),
        onOpenLicenses: () => opened.add("licenses"),
        onOpenLogs: () => opened.add("logs"),
        connections: const [Text("mail card")],
      ),
      overrides: [...widgetTestOverrides(), _version],
    );

    spot<SettingsScreen>().spotText(t.settings.title).existsOnce();
    await act.tap(spotText(t.settings.appearance.themeDark));
    final element = tester.element(find.byType(SettingsScreen));
    final container = ProviderScope.containerOf(element);
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);

    await act.tap(spotText(t.settings.haptics.off));
    expect(container.read(settingsProvider).haptics, isFalse);
    expect(AppHaptics.enabled, isFalse);
    expect((await SharedPreferences.getInstance()).getBool("settings.haptics"), isFalse);
    await act.tap(spotText(t.settings.haptics.on));
    expect(AppHaptics.enabled, isTrue);

    await tester.scrollUntilVisible(find.text(t.settings.household.newInvite), 200);
    spotText("Dom").existsOnce();
    // Szymon and Ola settle; there is room to invite more people.
    spotText(t.settings.household.inviteMore(a: "Szymon", b: "Ola")).existsOnce();
    expect(
      find.byWidgetPredicate((widget) => widget is AppIconButton && widget.tooltip == t.settings.household.rename),
      findsOneWidget,
    );
    await act.tap(spotText(t.settings.household.changeRatio));
    await tester.scrollUntilVisible(find.text("mail card"), 200);
    spotText("mail card").existsOnce();
    await tester.ensureVisible(find.text(t.settings.board.open));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.settings.board.open));
    expect(opened, ["ratios", "board"]);
  });

  testWidgets("the version opens the logs after enough taps; the card opens about with the licenses", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      SettingsScreen(
        onBack: () {},
        onOpenRatios: () {},
        onOpenBoard: () {},
        onOpenLicenses: () => opened.add("licenses"),
        onOpenLogs: () => opened.add("logs"),
      ),
      overrides: [...widgetTestOverrides(), _version],
    );
    final version = find.text(t.settings.about.short(version: "0.1.2", build: "3"));
    await tester.scrollUntilVisible(version, 200);
    await tester.pumpAndSettle();

    for (var i = 1; i < AboutConfig.tapsToLogs; i++) {
      await tester.tap(version);
      await tester.pump();
    }
    expect(opened, isEmpty);
    await tester.tap(version);
    await tester.pump();
    expect(opened, ["logs"]);

    await tester.tap(find.text(t.settings.about.hint));
    await tester.pumpAndSettle();
    spotText(t.settings.about.versionLabel(version: "0.1.2", build: "3")).existsOnce();
    await act.tap(spotText(t.settings.about.licenses));
    await tester.pumpAndSettle();
    expect(opened, ["logs", "licenses"]);
    // The countdown hint's timer.
    await tester.pump(AboutConfig.tapPause);
  });

  testWidgets("leaving the household asks first and says why it cannot go on before a sync", (tester) async {
    await pumpApp(
      tester,
      SettingsScreen(onBack: () {}, onOpenRatios: () {}, onOpenBoard: () {}, onOpenLicenses: () {}, onOpenLogs: () {}),
      overrides: [...widgetTestOverrides(), _version, householdActionsProvider.overrideWith(_UnsyncedActions.new)],
    );
    await tester.scrollUntilVisible(find.text(t.settings.household.leave.button), 200);
    await tester.ensureVisible(find.text(t.settings.household.leave.button));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.settings.household.leave.button));
    await tester.pumpAndSettle();
    spotText(t.settings.household.leave.title(name: "Dom")).existsOnce();
    spotText(t.settings.household.leave.access).existsOnce();

    await act.tap(spotText(t.settings.household.leave.confirm));
    await tester.pumpAndSettle();
    spotText(t.common.notSynced).existsOnce();

    await act.tap(spotText(t.common.cancel));
    await tester.pumpAndSettle();
    spotText(t.settings.household.leave.access).doesNotExist();
  });

  testWidgets("only my own row offers a profile photo; a file that is no photo says so", (tester) async {
    await pumpApp(
      tester,
      SettingsScreen(onBack: () {}, onOpenRatios: () {}, onOpenBoard: () {}, onOpenLicenses: () {}, onOpenLogs: () {}),
      overrides: [...widgetTestOverrides(), _version, photoTakerProvider.overrideWithValue(FakePhotoTaker())],
    );
    final photo = t.settings.profilePhoto;
    final button = find.byWidgetPredicate((widget) => widget is AppIconButton && widget.tooltip == photo.title);
    await tester.scrollUntilVisible(button, 200);
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    spotText(photo.take).existsOnce();
    spotText(photo.remove).doesNotExist();

    await tester.runAsync(() async {
      await tester.tap(find.text(photo.choose));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    spotText(photo.error).existsOnce();
  });

  testWidgets("A takes someone out after a confirmation, and the account can be deleted", (tester) async {
    final removed = <String>[];
    var deleted = false;
    await pumpApp(
      tester,
      SettingsScreen(onBack: () {}, onOpenRatios: () {}, onOpenBoard: () {}, onOpenLicenses: () {}, onOpenLogs: () {}),
      overrides: [
        ...widgetTestOverrides(),
        _version,
        householdActionsProvider.overrideWith(() => _RemovingActions(removed)),
        accountActionsProvider.overrideWith(() => _FakeAccount(() => deleted = true)),
      ],
    );
    final remove = t.settings.household.remove;
    final button = find.byWidgetPredicate(
      (widget) => widget is AppIconButton && widget.tooltip == remove.button(name: "Ola"),
    );
    await tester.scrollUntilVisible(button, 200);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(removed, isEmpty);
    await act.tap(spotText(remove.confirm));
    await tester.pumpAndSettle();
    expect(removed, ["Ola"]);
    spotText(remove.confirm).doesNotExist();

    final delete = t.common.deleteAccount;
    await tester.scrollUntilVisible(find.text(delete.button), 200);
    await tester.ensureVisible(find.text(delete.button));
    await tester.pumpAndSettle();
    await act.tap(spotText(delete.button));
    await tester.pumpAndSettle();
    spotText(delete.stays).existsOnce();
    expect(deleted, isFalse);
    await act.tap(spotText(delete.confirm));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });
}

class _RemovingActions extends HouseholdActions {
  _RemovingActions(this.removed);

  final List<String> removed;

  @override
  Future<void> removeMember(Member member) async => removed.add(member.name);
}

class _FakeAccount extends AccountActions {
  _FakeAccount(this.onDelete);

  final VoidCallback onDelete;

  @override
  Future<void> delete() async => onDelete();
}

class _UnsyncedActions extends HouseholdActions {
  @override
  Future<void> leave() => throw const NotSyncedException();
}
