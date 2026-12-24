import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/household_state.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/person_avatar.dart";
import "../../../widgets/status_badge.dart";
import "../models/agenda_entry.dart";
import "../utils/agenda.dart";
import "../utils/entry_style.dart";

/// An event (in its person's colour, "Dom" in mustard) or a task due that day. A multi-day event says which of its
/// days [day] is.
class AgendaRow extends ConsumerWidget {
  const AgendaRow({required this.entry, required this.day, required this.household, required this.onTap, super.key});

  final AgendaEntry entry;

  /// The day the agenda shows.
  final DateTime day;
  final HouseholdState? household;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar;
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final c = context.appColors;
    final (Color color, Color onColor, String time, String title, String detail, Widget? trailing) = switch (entry) {
      AgendaEvent(:final event) => () {
        final member = household?.memberById(event.memberId);
        final endsAt = event.endsAt;
        final whose = member == null ? t.home : t.calendarOf(name: member.name);
        final tone = member == null ? null : household?.toneOf(member);
        final (:background, :foreground) = entryColors(entry, household, c);
        final span = spanOf(event, day);
        final firstDay = span == null || span.n == 1;
        final lastDay = span == null || span.n == span.count;
        final time = event.allDay || coversWholeDay(event, day) || (!firstDay && endsAt == null)
            ? t.allDay
            : firstDay
            ? formatTime(event.startsAt)
            : t.until(time: formatTime(endsAt!));
        return (
          background,
          foreground,
          time,
          event.busyOnly ? t.event.busy : event.title,
          [
            if (span != null) t.dayOf(n: span.n, count: span.count),
            if (span != null && firstDay) t.untilDay(day: formatDay(eventDays(event).last)),
            if (!event.allDay && endsAt != null && firstDay && lastDay) t.until(time: formatTime(endsAt)),
            ?event.place,
            whose,
          ].join(" · "),
          tone == null ? null : PersonDot(tone: tone),
        );
      }(),
      AgendaDeadline(:final deadline) => (
        c.mustardSoft,
        c.onMustardSoft,
        t.allDay,
        deadline.title,
        "${deadlineCategoryName(deadline, categories)} · ${t.home}",
        Icon(deadlineCategoryIcon(deadline, categories), size: AppSizes.iconSmall, color: c.onMustardSoft),
      ),
      AgendaMedicine(:final medicine, :final prescription) => (
        c.sageSoft,
        c.onSageSoft,
        t.allDay,
        prescription ? t.medicine.prescriptionEnds(name: medicine.name) : t.medicine.purchase(name: medicine.name),
        t.medicine.detail,
        Icon(AppIcons.drop, size: AppSizes.iconSmall, color: c.onSageSoft),
      ),
      AgendaTask(:final task) => (
        c.surface,
        c.ink,
        "",
        task.title,
        switch (household?.memberById(task.ownerId)) {
          final owner? => owner.name,
          null => context.t.calendar.tasks.shared,
        },
        StatusBadge(label: t.taskBadge, tone: StatusTone.neutral, icon: AppIcons.listChecks),
      ),
    };
    return AppCard(
      onTap: onTap,
      color: color,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      semanticLabel: [time, title, detail].where((part) => part.isNotEmpty).join(", "),
      child: Row(
        children: [
          SizedBox(
            // Grows with the text, so "cały dzień" breaks only between the words.
            width: MediaQuery.textScalerOf(context).scale(AppSizes.tap),
            child: Text(time, style: context.typo.secondary.copyWith(color: onColor)),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.typo.bodyStrong.copyWith(color: onColor)),
                if (detail.isNotEmpty) Text(detail, style: context.typo.secondary.copyWith(color: onColor)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
