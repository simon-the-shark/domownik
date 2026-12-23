import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../models/person_tone.dart";
import "../theme/theme_context.dart";

/// Circle with a person's initial in their colour, or with their [photo] in a ring of that colour
/// (docs/design/components/PersonAvatar.md). `MemberAvatar` fills it in for a household member.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({required this.tone, required this.initial, this.photo, this.size = AppSizes.avatar, super.key});

  final PersonTone tone;
  final String initial;
  final ImageProvider? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final photo = this.photo;
    final (fill, onFill) = switch (tone) {
      PersonTone.a => (c.personAFill, c.onCobalt),
      PersonTone.b => (c.personBFill, c.onMustard),
      PersonTone.c => (c.personCFill, c.onClaySoft),
      PersonTone.d => (c.personDFill, c.onSageSoft),
    };
    final letter = Center(
      child: Text(
        initial,
        style: context.typo.badge.copyWith(color: onFill, fontSize: size * _initialScale, height: 1),
        textScaler: TextScaler.noScaling,
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        child: photo == null
            ? letter
            : Padding(
                padding: const EdgeInsets.all(AppSizes.hairline * 2),
                child: ClipOval(
                  child: Image(
                    image: photo,
                    fit: BoxFit.cover,
                    // The screen reader hears the initial, as without a photo.
                    semanticLabel: initial,
                    gaplessPlayback: true,
                    frameBuilder: (_, image, frame, _) => frame == null ? letter : image,
                    errorBuilder: (_, _, _) => letter,
                  ),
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
    this.photoA,
    this.photoB,
    this.size = AppSizes.avatar,
    super.key,
  });

  final String initialA;
  final String initialB;
  final ImageProvider? photoA;
  final ImageProvider? photoB;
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
            ringed(PersonAvatar(tone: PersonTone.a, initial: initialA, photo: photoA, size: size)),
            Positioned(
              left: outer - AppSpacing.sm,
              child: ringed(PersonAvatar(tone: PersonTone.b, initial: initialB, photo: photoB, size: size)),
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
