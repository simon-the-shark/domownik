import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../providers/attachments_provider.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_icon_button.dart";
import "app_shapes.dart";
import "photo_problem.dart";
import "photo_viewer.dart";
import "pressable.dart";

/// A photo kept with a record, shown right in the content. A tap opens it over the whole screen.
class AttachmentPhoto extends ConsumerWidget {
  const AttachmentPhoto({required this.row, required this.onRemove, super.key});

  final Attachment row;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.common.attachments;
    final provider = attachmentPhotoProvider(row.ownerId.uuid, row.id!);
    final photo = ref.watch(provider);
    final bytes = photo.value;
    return Stack(
      children: [
        if (bytes != null)
          Pressable(
            onTap: () => unawaited(showPhotoViewer(context, bytes: bytes, name: row.fileName, mimeType: row.mimeType)),
            shape: AppShapes.rounded(AppRadius.md),
            semanticLabel: t.openPhoto,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: AppShapes.rounded(AppRadius.md)),
              child: ColoredBox(
                color: context.appColors.surfaceSunk,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: AppSizes.photoMax),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Image.memory(
                      bytes,
                      width: constraints.maxWidth,
                      fit: BoxFit.contain,
                      // Decoded at the size it is shown in: a note may hold many photos.
                      cacheWidth: (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)).round(),
                      gaplessPlayback: true,
                      semanticLabel: row.fileName,
                      frameBuilder: (context, child, frame, _) => frame == null ? const _Loading() : child,
                      errorBuilder: (context, _, _) => PhotoProblem(message: t.cannotShow),
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (photo.isLoading)
          const _Loading()
        else
          Padding(
            // Room for the button on top of it.
            padding: const EdgeInsets.only(right: AppSizes.tap + AppSpacing.sm),
            child: PhotoProblem(
              message: row.uploadedAt == null ? t.stillSending : t.downloadFailed,
              onTap: () => ref.invalidate(provider),
            ),
          ),
        Positioned(
          top: AppSpacing.sm,
          right: bytes == null ? 0 : AppSpacing.sm,
          child: AppIconButton(icon: AppIcons.x, tooltip: t.remove, onPressed: onRemove),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Skeletonizer(
    child: Bone(
      width: double.infinity,
      height: AppSizes.photoLoading,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
  );
}
