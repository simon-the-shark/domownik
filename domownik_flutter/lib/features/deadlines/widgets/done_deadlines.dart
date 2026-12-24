import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";

/// Deadlines dealt with, folded under "Załatwione (n)"; a tapped one opens with its notes and files.
class DoneDeadlines extends HookWidget {
  const DoneDeadlines({required this.deadlines, required this.onOpen, super.key});

  final IList<Deadline> deadlines;
  final ValueChanged<Deadline> onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t.deadlines;
    final open = useState(false);
    if (deadlines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: t.doneCount(n: deadlines.length),
              icon: open.value ? AppIcons.caretUp : AppIcons.caretDown,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: () => open.value = !open.value,
            ),
          ),
          if (open.value)
            for (final deadline in deadlines) ...[
              const Gap(AppSpacing.sm),
              AppCard(
                key: ValueKey(deadline.id),
                onTap: () => onOpen(deadline),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(deadline.title, style: context.typo.bodyStrong),
                    Text(
                      t.doneRow(due: formatDay(readDay(deadline.dueOn)), done: formatDay(dateOnly(deadline.doneAt!))),
                      style: context.typo.secondary,
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
