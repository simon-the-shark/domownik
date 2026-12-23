import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show SelectionArea;

import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../api/events_repository.dart";
import "../utils/tomojdom_meeting.dart";

/// A meeting of the housing community, only to read: it follows ToMojDom (see [isTomojdomMeeting]). It can be deleted
/// from the calendar.
class MeetingSheet extends HookConsumerWidget {
  const MeetingSheet({required this.event, required this.onDeleted, super.key});

  final CalendarEvent event;
  final ValueChanged<CalendarEvent> onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar.meeting;
    final day = formatDay(event.startsAt.toLocal());
    final start = formatTime(event.startsAt);
    final endsAt = event.endsAt;
    final delete = useSave(() async {
      await ref.read(eventsRepositoryProvider.notifier).delete(event);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      onDeleted(event);
    });

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The link to the meeting is in the notes.
          SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(event.title, style: context.typo.bodyStrong),
                const Gap(AppSpacing.md),
                _Line(
                  icon: AppIcons.calendarBlank,
                  text: endsAt == null
                      ? t.when(day: day, start: start)
                      : t.whenUntil(day: day, start: start, end: formatTime(endsAt)),
                ),
                if (event.place case final place?) _Line(icon: AppIcons.mapPin, text: place),
                if (meetingNotes(event) case final notes?) _Line(icon: AppIcons.link, text: notes),
              ],
            ),
          ),
          const Gap(AppSpacing.sm),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          AppButton(
            label: context.t.common.delete,
            icon: AppIcons.trash,
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: delete,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSizes.icon, color: context.appColors.inkMuted),
        const Gap(AppSpacing.md),
        Expanded(child: Text(text, style: context.typo.body)),
      ],
    ),
  );
}
