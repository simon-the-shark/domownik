import "dart:convert";

import "package:domownik/models/person_tone.dart";
import "package:domownik/theme/theme_context.dart";
import "package:domownik/widgets/person_avatar.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

/// A small gradient in place of a photo.
final _photo = MemoryImage(
  base64Decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAmElEQVR42g3JoQ0EIAwAwB/sh2CCV01lJWkqKquaCgSSVKMJA6AY"
    "6zl7ny/1QgFkTOpUk2gRXvp9vtKLBIixqEtNoSV45YX1YgFmbOpW02gZXnvRemkBzbipt5qNVsPbXoxeRsAwHuqj5qA18I4Xs5cZ"
    "MI2n+qw5aU2888XuZQds462+a25aG+9+cXo5Acf4qJ+ah9bBe35/v/NlAY5uki0AAAAASUVORK5CYII=",
  ),
);

@widgetbook.UseCase(name: "Single", type: PersonAvatar)
Widget buildPersonAvatarUseCase(BuildContext context) => Center(
  child: PersonAvatar(
    tone: context.knobs.object.dropdown(label: "tone", options: PersonTone.values),
    initial: context.knobs.string(label: "initial", initialValue: "O"),
    photo: context.knobs.boolean(label: "photo") ? _photo : null,
    size: context.knobs.double.slider(label: "size", initialValue: 28, min: 20, max: 64),
  ),
);

@widgetbook.UseCase(name: "Pair", type: PersonAvatarPair)
Widget buildPersonAvatarPairUseCase(BuildContext context) => Center(
  child: PersonAvatarPair(
    initialA: context.knobs.string(label: "initialA", initialValue: "S"),
    initialB: context.knobs.string(label: "initialB", initialValue: "O"),
    size: context.knobs.double.slider(label: "size", initialValue: 28, min: 20, max: 64),
    photoA: context.knobs.boolean(label: "photoA") ? _photo : null,
    photoB: context.knobs.boolean(label: "photoB") ? _photo : null,
    ringColor: context.appColors.surface,
  ),
);

@widgetbook.UseCase(name: "Dot", type: PersonDot)
Widget buildPersonDotUseCase(BuildContext context) => Center(
  child: PersonDot(
    tone: context.knobs.object.dropdown(label: "tone", options: PersonTone.values),
  ),
);
