import "package:domownik/models/person_slot.dart";
import "package:domownik/theme/theme_context.dart";
import "package:domownik/widgets/person_avatar.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Single", type: PersonAvatar)
Widget buildPersonAvatarUseCase(BuildContext context) => Center(
  child: PersonAvatar(
    slot: context.knobs.object.dropdown(label: "slot", options: PersonSlot.values),
    initial: context.knobs.string(label: "initial", initialValue: "O"),
    size: context.knobs.double.slider(label: "size", initialValue: 28, min: 20, max: 64),
  ),
);

@widgetbook.UseCase(name: "Pair", type: PersonAvatarPair)
Widget buildPersonAvatarPairUseCase(BuildContext context) => Center(
  child: PersonAvatarPair(
    initialA: context.knobs.string(label: "initialA", initialValue: "S"),
    initialB: context.knobs.string(label: "initialB", initialValue: "O"),
    size: context.knobs.double.slider(label: "size", initialValue: 28, min: 20, max: 64),
    ringColor: context.appColors.surface,
  ),
);

@widgetbook.UseCase(name: "Dot", type: PersonDot)
Widget buildPersonDotUseCase(BuildContext context) => Center(
  child: PersonDot(
    slot: context.knobs.object.dropdown(label: "slot", options: PersonSlot.values),
  ),
);
