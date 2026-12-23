import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/attachment_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/member_photo_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/member_avatar.dart";
import "../../../widgets/undo_snackbar.dart";

/// The signed-in person's profile photo: a new one from the camera or the gallery, or none. A local write: the others
/// see it after the next sync.
class ProfilePhotoSheet extends HookConsumerWidget {
  const ProfilePhotoSheet({required this.me, super.key});

  final Member me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.profilePhoto;
    final action = useAsyncAction();
    final taker = ref.watch(photoTakerProvider);
    final hasPhoto = ref.watch(memberPhotosProvider.select((photos) => photos.value?.containsKey(me.id) ?? false));

    void pick(Future<PendingAttachment?> Function({double maxSide}) source) => unawaited(
      action.run(() async {
        final photo = await source(maxSide: AttachmentConfig.maxProfilePhotoSide);
        if (photo == null) return;
        final saved = await ref.read(memberPhotoWriterProvider.notifier).replace(me.id!, photo);
        if (!saved) throw const FormatException("Not a photo");
      }),
    );

    Future<void> remove() async {
      final removed = await ref.read(memberPhotoWriterProvider.notifier).remove(me.id!);
      if (!context.mounted) return;
      final writer = ref.read(attachmentWriterProvider.notifier);
      showUndoSnackbar(context, message: t.removed, onUndo: () => unawaited(writer.restoreOwned(removed)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: MemberAvatar(member: me, size: AppSizes.avatarLarge),
        ),
        const Gap(AppSpacing.md),
        Text(
          t.hint,
          style: context.typo.secondary.copyWith(color: context.appColors.inkMuted),
          textAlign: TextAlign.center,
        ),
        if (action.error != null) ...[
          const Gap(AppSpacing.sm),
          Text(
            t.error,
            style: context.typo.caption.copyWith(color: context.appColors.danger),
            textAlign: TextAlign.center,
          ),
        ],
        const Gap(AppSpacing.lg),
        AppButton(
          label: t.choose,
          icon: AppIcons.image,
          expand: true,
          onPressed: action.busy ? null : () => pick(taker.choose),
        ),
        if (taker.isSupported) ...[
          const Gap(AppSpacing.sm),
          AppButton(
            label: t.take,
            icon: AppIcons.camera,
            variant: AppButtonVariant.soft,
            expand: true,
            onPressed: action.busy ? null : () => pick(taker.take),
          ),
        ],
        if (hasPhoto) ...[
          const Gap(AppSpacing.sm),
          AppButton(
            label: t.remove,
            icon: AppIcons.trash,
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: action.busy ? null : () => unawaited(action.run(remove)),
          ),
        ],
      ],
    );
  }
}
