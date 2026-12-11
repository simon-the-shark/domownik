import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../models/person_tone.dart";
import "../theme/theme_context.dart";

/// Circle with a person's initial in their colour (docs/design/components/PersonAvatar.md).
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.tone, required this.initial, this.size = AppSizes.avatar, super.key});

  final PersonTone tone;
  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final (fill, onFill) = switch (tone) {
      PersonTone.a => (c.personAFill, c.onCobalt),
      PersonTone.b => (c.personBFill, c.onMustard),
      PersonTone.c => (c.personCFill, c.onClaySoft),
      PersonTone.d => (c.personDFill, c.onSageSoft),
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
    required this.ringColor,
    this.size = AppSizes.avatar,
    super.key,
  });

  final String initialA;
  final String initialB;
  final double size;

  /// The colour behind the pair (`surface` on a card, `bg` on the screen background).
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final ring = ringColor;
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
            ringed(PersonAvatar(tone: PersonTone.a, initial: initialA, size: size)),
            Positioned(
              left: outer - AppSpacing.sm,
              child: ringed(PersonAvatar(tone: PersonTone.b, initial: initialB, size: size)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 8 px dot in a person's colour. Always next to a name or initial.
class PersonDot extends StatelessWidget {
  const PersonDot({required this.tone, super.key});

  final PersonTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return SizedBox.square(
      dimension: AppSizes.personDot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (tone) {
            PersonTone.a => c.personA,
            PersonTone.b => c.personB,
            PersonTone.c => c.personC,
            PersonTone.d => c.personD,
          },
        ),
      ),
    );
  }
}
