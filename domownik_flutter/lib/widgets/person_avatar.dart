// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../models/person_slot.dart";
import "../theme/theme_context.dart";

/// Circle with a person's initial in their colour (docs/design/components/PersonAvatar.md).
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.slot, required this.initial, this.size = AppSizes.avatar, super.key});

  final PersonSlot slot;
  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final (fill, onFill) = switch (slot) {
      PersonSlot.a => (c.personAFill, c.onCobalt),
      PersonSlot.b => (c.personBFill, c.onMustard),
    };
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        child: Center(
          child: Text(
            initial,
            style: context.typo.badge.copyWith(color: onFill, fontSize: size * _initialScale, height: 1),
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }

  static const _initialScale = 0.46;
}

/// Both avatars overlapping by 8 px with a ring in the background colour: "shared".
class PersonAvatarPair extends StatelessWidget {
  const PersonAvatarPair({
    required this.initialA,
    required this.initialB,
    this.size = AppSizes.avatar,
    this.ringColor,
    super.key,
  });

  final String initialA;
  final String initialB;
  final double size;

  /// Defaults to `surface`; pass `bg` when the pair stands on the screen background.
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final ring = ringColor ?? context.appColors.surface;
    Widget ringed(Widget child) => DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: Padding(padding: const EdgeInsets.all(AppSizes.hairline * 2), child: child),
    );
    final outer = size + AppSizes.hairline * 4;
    return Semantics(
      label: "$initialA, $initialB",
      child: SizedBox(
        width: outer * 2 - AppSpacing.sm,
        height: outer,
        child: Stack(
          children: [
            ringed(PersonAvatar(slot: PersonSlot.a, initial: initialA, size: size)),
            Positioned(
              left: outer - AppSpacing.sm,
              child: ringed(PersonAvatar(slot: PersonSlot.b, initial: initialB, size: size)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 8 px dot in a person's colour. Always next to a name or initial.
class PersonDot extends StatelessWidget {
  const PersonDot({required this.slot, super.key});

  final PersonSlot slot;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.personDot,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: slot == PersonSlot.a ? context.appColors.personA : context.appColors.personB,
      ),
    ),
  );
}
