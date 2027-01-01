import "dart:async";

import "dart:typed_data";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/attachment_config.dart";
import "../config/motion_config.dart";
import "../config/spacing_config.dart";
import "../core/share.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_icon_button.dart";
import "photo_problem.dart";

/// Opens a photo over the whole screen, to zoom in on; from there it can be shared or saved elsewhere.
Future<void> showPhotoViewer(
  BuildContext context, {
  required Uint8List bytes,
  required String name,
  required String mimeType,
}) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: context.t.common.close,
  barrierColor: context.appColors.scrim,
  transitionDuration: context.reduceMotion ? Duration.zero : MotionConfig.enter,
  pageBuilder: (context, _, _) => PhotoViewer(bytes: bytes, name: name, mimeType: mimeType),
);

/// The photo of [showPhotoViewer] with its buttons.
class PhotoViewer extends StatelessWidget {
  const PhotoViewer({required this.bytes, required this.name, required this.mimeType, super.key});

  final Uint8List bytes;
  final String name;
  final String mimeType;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      InteractiveViewer(
        maxScale: AttachmentConfig.photoMaxZoom,
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          semanticLabel: name,
          errorBuilder: (context, _, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: PhotoProblem(message: context.t.common.attachments.cannotShow),
            ),
          ),
        ),
      ),
      SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconButton(
                  icon: AppIcons.shareNetwork,
                  tooltip: context.t.common.attachments.share,
                  onPressed: () => unawaited(AppShare.bytesFile(bytes, name: name, mimeType: mimeType)),
                ),
                const Gap(AppSpacing.sm),
                AppIconButton(
                  icon: AppIcons.x,
                  tooltip: context.t.common.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
