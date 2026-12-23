import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../config/spacing_config.dart";
import "../models/household_state.dart";
import "../providers/household_provider.dart";
import "../providers/member_photo_provider.dart";
import "person_avatar.dart";

/// A household member's [PersonAvatar]: their profile photo, or the initial until there is one.
class MemberAvatar extends ConsumerWidget {
  const MemberAvatar({required this.member, this.size = AppSizes.avatar, super.key});

  final Member member;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PersonAvatar(
    tone: ref.watch(householdStateProvider).value?.toneOf(member) ?? member.tone,
    initial: member.initial,
    photo: _photoOf(context, ref, member, size),
    size: size,
  );
}

const _decodeScale = 2;

/// The [PersonAvatarPair] of A and B with their profile photos.
class MemberAvatarPair extends ConsumerWidget {
  const MemberAvatarPair({required this.a, required this.b, required this.ringColor, super.key});

  final Member a;
  final Member b;

  /// See [PersonAvatarPair.ringColor].
  final Color ringColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PersonAvatarPair(
    initialA: a.initial,
    initialB: b.initial,
    photoA: _photoOf(context, ref, a, AppSizes.avatar),
    photoB: _photoOf(context, ref, b, AppSizes.avatar),
    ringColor: ringColor,
  );
}

/// Decoded small, but large enough for the shorter side to fill the circle; null shows the initial.
ImageProvider? _photoOf(BuildContext context, WidgetRef ref, Member member, double size) {
  final id = member.id;
  final bytes = id == null ? null : ref.watch(memberPhotoProvider(id)).value;
  if (bytes == null) return null;
  final pixels = (size * _decodeScale * MediaQuery.devicePixelRatioOf(context)).ceil();
  return ResizeImage(MemoryImage(bytes), width: pixels, height: pixels, policy: ResizeImagePolicy.fit);
}
