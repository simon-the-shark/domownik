import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/module_tile.dart";
import "package:domownik/widgets/module_tone.dart";
import "package:domownik/widgets/status_badge.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: ModuleTile)
Widget buildModuleTileUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 180,
    child: ModuleTile(
      tone: context.knobs.object.dropdown(label: "tone", options: ModuleTone.values),
      icon: AppIcons.shieldCheck,
      title: context.knobs.string(label: "title", initialValue: "OC auta"),
      status: context.knobs.stringOrNull(label: "status", initialValue: "wykup za 9 dni"),
      badge: context.knobs.boolean(label: "badge")
          ? const StatusBadge(label: "za 7 dni", tone: StatusTone.warning)
          : null,
      onTap: () {},
    ),
  ),
);
