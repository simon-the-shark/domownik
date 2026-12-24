import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/status_badge.dart";
import "../utils/medicine_rules.dart";

/// The half-yearly review of the medicine cabinet: every medicine, expired ones first, each to keep, throw away or
/// put on the shopping list. What was looked at is greyed out for this review only.
class ReviewSheet extends HookConsumerWidget {
  const ReviewSheet({required this.onDiscard, required this.onRunningOut, super.key});

  final ValueChanged<Medicine> onDiscard;
  final ValueChanged<Medicine> onRunningOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.review;
    final reviewed = useState<ISet<UuidValue>>(const ISetConst({}));
    final medicines =
        (ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]))
            .where((item) => item.kind == MedicineKind.medicine)
            .toList()
          ..sort(byExpiry);
    void mark(Medicine medicine) => reviewed.value = reviewed.value.add(medicine.id!);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          Text(
            t.progress(done: reviewed.value.length, all: medicines.length),
            style: context.typo.bodyStrong,
          ),
          const Gap(AppSpacing.md),
          for (final medicine in medicines)
            Opacity(
              opacity: reviewed.value.contains(medicine.id) ? AppOpacity.checkedItem : 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(medicine.name, style: context.typo.bodyStrong),
                          if (medicine.expiresOn case final expires?)
                            StatusBadge(
                              label: switch (expiryState(expires)) {
                                ExpiryState.expired => context.t.medicine.medicines.expired,
                                _ => context.t.medicine.medicines.expiresOn(date: formatDay(readDay(expires))),
                              },
                              tone: switch (expiryState(expires)) {
                                ExpiryState.expired => StatusTone.danger,
                                ExpiryState.soon => StatusTone.warning,
                                ExpiryState.ok => StatusTone.neutral,
                              },
                            ),
                        ],
                      ),
                    ),
                    const Gap(AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        AppButton(
                          label: t.keep,
                          variant: AppButtonVariant.soft,
                          size: AppButtonSize.small,
                          onPressed: () => mark(medicine),
                        ),
                        AppButton(
                          label: t.discard,
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.small,
                          onPressed: () => onDiscard(medicine),
                        ),
                        AppButton(
                          label: context.t.medicine.medicines.runningOut,
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.small,
                          onPressed: () {
                            mark(medicine);
                            onRunningOut(medicine);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
