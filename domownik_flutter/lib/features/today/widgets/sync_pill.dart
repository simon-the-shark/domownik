import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/sync_status_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";

/// Synced / waiting / offline / too old to sync, never blocking anything.
class SyncPill extends ConsumerWidget {
  const SyncPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.today.sync;
    final c = context.appColors;
    final (icon, label) = switch (ref.watch(syncStatusProvider)) {
      SyncStatus.synced => (AppIcons.cloudCheck, t.synced),
      SyncStatus.pending => (AppIcons.arrowsClockwise, t.pending),
      SyncStatus.offline => (AppIcons.cloudSlash, t.offline),
      SyncStatus.outdated => (AppIcons.cloudSlash, t.outdated),
    };
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceSunk, borderRadius: BorderRadius.circular(AppRadius.full)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSizes.iconSmall, color: c.inkMuted),
                const Gap(AppSpacing.xs),
                Text(label, style: context.typo.caption.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
