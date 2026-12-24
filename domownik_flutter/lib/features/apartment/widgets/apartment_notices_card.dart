import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/apartment_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/copy_text.dart";
import "../../../widgets/open_link.dart";
import "../../../widgets/status_badge.dart";

class ApartmentNoticesCard extends StatelessWidget {
  const ApartmentNoticesCard({required this.notices, required this.interactive, super.key});

  final List<ApartmentNotice> notices;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.notices;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          if (notices.isEmpty) Text(t.empty, style: context.typo.secondary),
          for (final notice in notices) ...[
            _NoticeRow(notice: notice, interactive: interactive),
            const Gap(AppSpacing.md),
          ],
          Text(t.portal, style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
        ],
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.notice, required this.interactive});

  final ApartmentNotice notice;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final t = context.t.apartment.notices;
    final (label, icon, tone) = switch (notice.kind) {
      ApartmentNoticeKind.resolution => (t.kinds.resolution, AppIcons.gavel, StatusTone.warning),
      ApartmentNoticeKind.announcement => (t.kinds.announcement, AppIcons.megaphone, StatusTone.info),
      ApartmentNoticeKind.meeting => (t.kinds.meeting, AppIcons.users, StatusTone.cobalt),
    };
    final at = notice.at;
    final when = at == null
        ? null
        : notice.kind == ApartmentNoticeKind.meeting
        ? "${formatDay(at.toLocal())} ${formatTime(at)}"
        : formatDay(readDay(at));
    final link = notice.link ?? ApartmentConfig.portalUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(label: label, tone: tone, icon: icon),
            if (when != null) Text(when, style: context.typo.caption),
          ],
        ),
        const Gap(AppSpacing.xs),
        Text(notice.title, style: context.typo.bodyStrong),
        if (notice.body case final body?) Text(body, style: context.typo.body),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: AppSpacing.xs,
            children: [
              AppButton(
                label: context.t.common.openLink,
                icon: AppIcons.link,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: () {
                  if (interactive) openLink(context, link);
                },
              ),
              AppButton(
                label: t.copyLink,
                icon: AppIcons.copy,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: () {
                  if (interactive) copyText(context, link, message: t.copied);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
