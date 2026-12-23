import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_button.dart";
import "app_icon_button.dart";
import "app_shapes.dart";
import "pressable.dart";

/// Names of files kept with a record, plus the actions that add or remove one.
class AttachmentList extends StatelessWidget {
  const AttachmentList({
    required this.names,
    required this.onAddPhoto,
    required this.onAddFile,
    required this.onOpen,
    required this.onRemove,
    this.anyFile = false,
    super.key,
  });

  final List<String> names;
  final VoidCallback onAddPhoto;
  final VoidCallback onAddFile;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onRemove;

  /// The file button picks any kind of file, not only a PDF.
  final bool anyFile;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.attachments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.title, style: context.typo.section),
        const Gap(AppSpacing.xs),
        for (final (index, name) in names.indexed)
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => onOpen(index),
                  shape: AppShapes.rounded(AppRadius.xs),
                  semanticLabel: name,
                  child: Text(name, style: context.typo.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              AppIconButton(icon: AppIcons.x, tooltip: t.remove, onPressed: () => onRemove(index)),
            ],
          ),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(
              label: t.addPhoto,
              icon: AppIcons.camera,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: onAddPhoto,
            ),
            AppButton(
              label: anyFile ? t.addAnyFile : t.addFile,
              icon: AppIcons.paperclip,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: onAddFile,
            ),
          ],
        ),
      ],
    );
  }
}
