import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:intl/intl.dart";
import "package:talker_flutter/talker_flutter.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../hooks/use_app_logs.dart";

/// The app's own log (Talker history), newest first: for finding out why something failed on a phone without a
/// computer attached. Reached by tapping the version in the settings; logs never hold personal data.
class LogsScreen extends HookWidget {
  const LogsScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settings.logs;
    final logs = useAppLogs();
    final problemsOnly = useState(false);
    final entries = problemsOnly.value ? logs.entries.where(_isProblem).toList() : logs.entries;

    void copy() {
      final text = entries.reversed.map((entry) => entry.generateTextMessage()).join("\n\n");
      unawaited(Clipboard.setData(ClipboardData(text: text)));
      showUndoSnackbar(context, message: t.copied);
    }

    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      trailing: [
        AppIconButton(icon: AppIcons.copy, tooltip: t.copy, onPressed: entries.isEmpty ? null : copy),
        AppIconButton(icon: AppIcons.trash, tooltip: t.clear, onPressed: logs.entries.isEmpty ? null : logs.clear),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: AppSegmentedControl(
            segments: [(false, t.all), (true, t.problems)],
            selected: problemsOnly.value,
            onChanged: (value) => problemsOnly.value = value,
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(message: t.empty, icon: AppIcons.notepad),
          )
        else
          SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (context, _) => const Gap(AppSpacing.sm),
            itemBuilder: (context, index) => _Entry(entry: entries[index]),
          ),
      ],
    );
  }
}

bool _isProblem(TalkerData entry) =>
    entry.exception != null ||
    entry.error != null ||
    switch (entry.logLevel) {
      LogLevel.warning || LogLevel.error || LogLevel.critical => true,
      _ => false,
    };

class _Entry extends HookWidget {
  const _Entry({required this.entry});

  final TalkerData entry;

  @override
  Widget build(BuildContext context) {
    final showStack = useState(false);
    final c = context.appColors;
    final problem = entry.exception ?? entry.error;
    final stack = entry.stackTrace;
    final hasStack = stack != null && stack != StackTrace.empty;
    final tone = switch (entry.logLevel) {
      LogLevel.error || LogLevel.critical => StatusTone.danger,
      LogLevel.warning => StatusTone.warning,
      LogLevel.info => StatusTone.cobalt,
      _ => problem == null ? StatusTone.neutral : StatusTone.danger,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusBadge(label: entry.title ?? entry.logLevel?.name ?? "", tone: tone),
              ),
              const Gap(AppSpacing.sm),
              Text(DateFormat.Hms().format(entry.time), style: context.typo.caption.copyWith(color: c.inkMuted)),
            ],
          ),
          if (entry.message case final message? when message.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(message, style: context.typo.secondary.copyWith(color: c.ink)),
          ],
          if (problem != null) ...[
            const Gap(AppSpacing.xs),
            Text("$problem", style: context.typo.caption.copyWith(color: c.danger)),
          ],
          if (hasStack) ...[
            const Gap(AppSpacing.xs),
            Pressable(
              onTap: () => showStack.value = !showStack.value,
              shape: AppShapes.pill,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.tap),
                child: Row(
                  children: [
                    Text(context.t.settings.logs.stackTrace, style: context.typo.caption.copyWith(color: c.cobalt)),
                    const Gap(AppSpacing.xs),
                    Icon(
                      showStack.value ? AppIcons.caretUp : AppIcons.caretDown,
                      size: AppSizes.iconBadge,
                      color: c.cobalt,
                    ),
                  ],
                ),
              ),
            ),
            if (showStack.value) Text("$stack", style: context.typo.caption.copyWith(color: c.inkMuted)),
          ],
        ],
      ),
    );
  }
}
