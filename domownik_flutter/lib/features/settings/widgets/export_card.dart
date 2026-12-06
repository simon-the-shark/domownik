import "package:clock/clock.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/share.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/month_key.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../api/data_exporter.dart";

/// Exports every record with its photos and PDFs as one zip, handed to the system share sheet.
class ExportCard extends HookConsumerWidget {
  const ExportCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.export;
    final action = useAsyncAction();
    final progress = useState<(int, int)?>(null);

    Future<void> export() async {
      final bytes = await ref
          .read(dataExporterProvider.notifier)
          .export(onFile: (done, total) => progress.value = (done, total));
      progress.value = null;
      await AppShare.bytesFile(
        bytes,
        name: t.fileName(date: dayKey(clock.now())),
        mimeType: "application/zip",
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.archive, size: AppSizes.icon, color: context.appColors.inkMuted),
              const Gap(AppSpacing.md),
              Expanded(child: Text(t.title, style: context.typo.section)),
            ],
          ),
          const Gap(AppSpacing.sm),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          AppButton(
            label: switch (progress.value) {
              (final done, final total) when action.busy => t.working(done: done, total: total),
              _ => t.button,
            },
            icon: AppIcons.archive,
            size: AppButtonSize.small,
            variant: AppButtonVariant.soft,
            onPressed: action.busy ? null : () => action.run(export),
          ),
          if (action.error != null) ...[
            const Gap(AppSpacing.xs),
            Text(t.failed, style: context.typo.caption.copyWith(color: context.appColors.danger)),
          ],
        ],
      ),
    );
  }
}
