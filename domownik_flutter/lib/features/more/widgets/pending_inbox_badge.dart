import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/inbox_provider.dart";
import "../../../widgets/status_badge.dart";

/// How many household e-mails wait to be reviewed; nothing when there are none. [short] shows only the number.
class PendingInboxBadge extends ConsumerWidget {
  const PendingInboxBadge({this.short = false, super.key});

  final bool short;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingInboxProvider).value?.length ?? 0;
    if (pending == 0) return const SizedBox.shrink();
    return StatusBadge(
      label: short ? "$pending" : context.t.more.inboxBadge(n: pending),
      tone: StatusTone.warning,
    );
  }
}
