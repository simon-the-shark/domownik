import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show SelectionArea;

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/attachments_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/open_attachment.dart";
import "../../../widgets/pressable.dart";

/// The message itself, to check what was read out of it: the sender, the plain text and the files. The text comes from
/// outside, so it is shown as it is: links in it can be copied, not tapped.
class MessageSheet extends ConsumerWidget {
  const MessageSheet({required this.document, super.key});

  final InboxDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.inbox;
    final id = document.id;
    final files = id == null ? null : ref.watch(recordAttachmentsProvider(id.uuid)).value;
    final body = document.bodyText?.trim() ?? "";
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(document.subject, style: context.typo.bodyStrong),
                const Gap(AppSpacing.xs),
                Text(
                  t.from(sender: document.sender, day: formatDay(readDay(document.receivedAt.toLocal()))),
                  style: context.typo.secondary,
                ),
                const Gap(AppSpacing.lg),
                if (body.isEmpty)
                  Text(t.message.empty, style: context.typo.secondary)
                else
                  Text(body, style: context.typo.body),
              ],
            ),
          ),
          if (files != null && files.isNotEmpty) ...[
            const Gap(AppSpacing.lg),
            Text(context.t.common.attachments.title, style: context.typo.section),
            for (final file in files)
              Pressable(
                onTap: () => unawaited(openAttachment(context, ref, file)),
                shape: AppShapes.rounded(AppRadius.xs),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.tap),
                  child: Row(
                    children: [
                      Icon(AppIcons.paperclip, size: AppSizes.icon, color: context.appColors.inkMuted),
                      const Gap(AppSpacing.sm),
                      Expanded(
                        child: Text(
                          file.fileName,
                          style: context.typo.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
