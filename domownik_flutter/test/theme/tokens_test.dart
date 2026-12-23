import "dart:convert";
import "dart:io";

import "package:domownik/config/spacing_config.dart";
import "package:domownik/theme/app_colors.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

/// Guards against drift between docs/design/tokens.json and the Dart theme.
void main() {
  final tokens = jsonDecode(File("../docs/design/tokens.json").readAsStringSync()) as Map<String, dynamic>;

  Map<String, Color> colorsOf(AppColors c) => {
    "bg": c.bg,
    "surface": c.surface,
    "surface-sunk": c.surfaceSunk,
    "line": c.line,
    "line-strong": c.lineStrong,
    "ink": c.ink,
    "ink-muted": c.inkMuted,
    "cobalt": c.cobalt,
    "on-cobalt": c.onCobalt,
    "cobalt-soft": c.cobaltSoft,
    "on-cobalt-soft": c.onCobaltSoft,
    "mustard": c.mustard,
    "on-mustard": c.onMustard,
    "mustard-soft": c.mustardSoft,
    "on-mustard-soft": c.onMustardSoft,
    "clay": c.clay,
    "clay-soft": c.claySoft,
    "on-clay-soft": c.onClaySoft,
    "sage": c.sage,
    "sage-soft": c.sageSoft,
    "on-sage-soft": c.onSageSoft,
    "person-a": c.personA,
    "person-a-fill": c.personAFill,
    "person-b": c.personB,
    "person-b-fill": c.personBFill,
    "person-c": c.personC,
    "person-c-fill": c.personCFill,
    "person-d": c.personD,
    "person-d-fill": c.personDFill,
    "warning": c.warning,
    "warning-soft": c.warningSoft,
    "on-warning-soft": c.onWarningSoft,
    "danger": c.danger,
    "danger-soft": c.dangerSoft,
    "on-danger-soft": c.onDangerSoft,
    "inverse": c.inverse,
    "on-inverse": c.onInverse,
    "inverse-action": c.inverseAction,
    "oczko-ring": c.oczkoRing,
    "oczko-disc": c.oczkoDisc,
    "oczko-center": c.oczkoCenter,
    "scrim": c.scrim,
  };

  Color parse(String hex) => Color(int.parse("FF${hex.substring(1)}", radix: 16));

  for (final (theme, colors) in [("light", AppColors.light), ("dark", AppColors.dark)]) {
    test("$theme colours match tokens.json", () {
      final list = (tokens["color"] as Map<String, dynamic>)["tokens"] as List<dynamic>;
      final byName = {for (final t in list.cast<Map<String, dynamic>>()) t["name"] as String: t};
      String resolve(String name) {
        final value = (byName[name]!["value"] as Map<String, dynamic>)[theme] as String;
        return value.startsWith("{") ? resolve(value.substring(1, value.length - 1)) : value;
      }

      final dart = colorsOf(colors);
      expect(dart.keys.toSet(), byName.keys.toSet());
      for (final name in byName.keys) {
        expect(dart[name], parse(resolve(name)), reason: name);
      }
    });
  }

  double px(Object? value) => double.parse((value! as String).replaceAll("px", ""));
  Map<String, Object?> group(String key) => {
    for (final t in ((tokens[key] as Map<String, dynamic>)["tokens"] as List<dynamic>).cast<Map<String, dynamic>>())
      t["name"] as String: t["value"],
  };

  test("spacing match tokens.json", () {
    final values = group("spacing");
    expect(AppSpacing.xxs, px(values["space-2xs"]), reason: "space-2xs");
    expect(AppSpacing.xs, px(values["space-xs"]), reason: "space-xs");
    expect(AppSpacing.sm, px(values["space-sm"]), reason: "space-sm");
    expect(AppSpacing.md, px(values["space-md"]), reason: "space-md");
    expect(AppSpacing.lg, px(values["space-lg"]), reason: "space-lg");
    expect(AppSpacing.xl, px(values["space-xl"]), reason: "space-xl");
    expect(AppSpacing.xxl, px(values["space-2xl"]), reason: "space-2xl");
    expect(AppSpacing.xxxl, px(values["space-3xl"]), reason: "space-3xl");
    expect(values.length, 8);
  });

  test("radii match tokens.json", () {
    final values = group("radius");
    expect(AppRadius.xs, px(values["radius-xs"]), reason: "radius-xs");
    expect(AppRadius.sm, px(values["radius-sm"]), reason: "radius-sm");
    expect(AppRadius.md, px(values["radius-md"]), reason: "radius-md");
    expect(AppRadius.lg, px(values["radius-lg"]), reason: "radius-lg");
    expect(AppRadius.xl, px(values["radius-xl"]), reason: "radius-xl");
    expect(AppRadius.full, px(values["radius-full"]), reason: "radius-full");
    expect(values.length, 6);
  });

  test("sizes match tokens.json", () {
    final values = group("size");
    expect(AppSizes.tap, px(values["size-tap"]), reason: "size-tap");
    expect(AppSizes.row, px(values["size-row"]), reason: "size-row");
    expect(AppSizes.button, px(values["size-button"]), reason: "size-button");
    expect(AppSizes.avatar, px(values["size-avatar"]), reason: "size-avatar");
    expect(AppSizes.avatarLarge, px(values["size-avatar-large"]), reason: "size-avatar-large");
    expect(AppSizes.icon, px(values["size-icon"]), reason: "size-icon");
    expect(AppSizes.tabBar, px(values["size-tabbar"]), reason: "size-tabbar");
    expect(AppSizes.contentMax, px(values["size-content-max"]), reason: "size-content-max");
    expect(AppSizes.contentWide, px(values["size-content-wide"]), reason: "size-content-wide");
    expect(AppSizes.twoColumnsMin, px(values["size-two-columns-min"]), reason: "size-two-columns-min");
    expect(AppSizes.cardMin, px(values["size-card-min"]), reason: "size-card-min");
    expect(AppSizes.rail, px(values["size-rail"]), reason: "size-rail");
    expect(AppSizes.sideBar, px(values["size-sidebar"]), reason: "size-sidebar");
    expect(AppSizes.sideBarRow, px(values["size-sidebar-row"]), reason: "size-sidebar-row");
    expect(AppSizes.dialog, px(values["size-dialog"]), reason: "size-dialog");
    expect(AppSizes.windowMedium, px(values["size-window-medium"]), reason: "size-window-medium");
    expect(AppSizes.windowWide, px(values["size-window-wide"]), reason: "size-window-wide");
    expect(values.length, 17);
  });

  test("opacities match tokens.json", () {
    final values = group("opacity");
    expect(AppOpacity.pressedOverlay, double.parse(values["pressed-overlay"]! as String), reason: "pressed-overlay");
    expect(AppOpacity.hoverOverlay, double.parse(values["hover-overlay"]! as String), reason: "hover-overlay");
    expect(AppOpacity.checkedItem, double.parse(values["checked-item"]! as String), reason: "checked-item");
    expect(AppOpacity.disabled, double.parse(values["disabled"]! as String), reason: "disabled");
    expect(AppOpacity.scrim, double.parse(values["scrim-opacity"]! as String), reason: "scrim-opacity");
    expect(AppOpacity.oczkoRing, double.parse(values["oczko-ring-opacity"]! as String), reason: "oczko-ring-opacity");
    expect(values.length, 6);
  });
}
