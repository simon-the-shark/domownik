import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/trips_repository.dart";
import "../models/number_validator.dart";
import "../models/rule_form.dart";
import "../utils/packing.dart";
import "../utils/trip_labels.dart";

/// Add a rule of my own or change one: what, how many, and when it applies. A built-in rule changed here becomes my
/// own version of it; the built-in one stays for the other person.
class RuleSheet extends HookConsumerWidget {
  const RuleSheet({
    required this.rule,
    required this.memberId,
    required this.tags,
    this.onReset,
    this.onDelete,
    super.key,
  });

  /// Null for a new rule.
  final EffectiveRule? rule;
  final UuidValue memberId;

  /// The tags to pick from (see [tagChoices]); a new one can still be typed.
  final List<String> tags;

  /// Back to the built-in rule (deletes my change).
  final VoidCallback? onReset;

  /// Deletes my own rule.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.rules.sheet;
    final row = rule?.rule;
    String text(int? value) => value?.toString() ?? "";
    final form = RuleFormForm(
      useFormGroup(
        () => RuleFormForm.formElements(
          row == null
              ? const RuleForm()
              : RuleForm(
                  name: row.name,
                  amount: "${row.amount}",
                  everyDays: text(row.everyDays),
                  extra: row.extra == 0 ? "" : "${row.extra}",
                  coldBelow: text(row.coldBelow),
                  hotFrom: text(row.hotFrom),
                  minNights: text(row.minNights),
                  tag: row.tag ?? "",
                ),
        ),
      ),
      null,
      null,
    );
    final category = useState(row?.category ?? PackingCategory.other);
    final rain = useState(row?.rain ?? false);
    bool sameTag(String a, String b) => a.toLowerCase() == b.toLowerCase();
    final known = switch (row?.tag) {
      final tag? when tags.any((own) => sameTag(own, tag)) => tag,
      _ => null,
    };
    // A tag from the list, or null; [typing] means a new one is typed into the tag field instead.
    final pickedTag = useState(known);
    final typing = useState(row?.tag != null && known == null);
    final snow = useState(row?.snow ?? false);
    final numberMessages = {WholeNumberValidator.key: (_) => t.number};
    final onReset = this.onReset;
    final onDelete = this.onDelete;

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final now = clock.now().toUtc();
      final base = switch (rule) {
        final rule? => ownRuleRow(rule, memberId, now),
        null => PackingRule(name: "", category: category.value, amount: 1, memberId: memberId, updatedAt: now),
      };
      final tag = typing.value ? model.tag.trim() : pickedTag.value ?? "";
      final saved = base.copyWith(
        name: model.name.trim(),
        category: category.value,
        amount: parseNumber(model.amount) ?? 1,
        everyDays: parseNumber(model.everyDays),
        extra: parseNumber(model.extra) ?? 0,
        coldBelow: parseNumber(model.coldBelow),
        hotFrom: parseNumber(model.hotFrom),
        minNights: parseNumber(model.minNights),
        tag: tag.isEmpty ? null : tag,
        rain: rain.value,
        snow: snow.value,
        enabled: true,
      );
      await ref.read(tripsRepositoryProvider.notifier).saveRule(saved);
      if (context.mounted) Navigator.of(context).pop();
    }

    Widget number(FormControl<String> control, String label, {bool signed = false}) => ReactiveAppTextField<String>(
      formControl: control,
      label: label,
      keyboardType: TextInputType.numberWithOptions(signed: signed),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(signed ? "[-−0-9]" : "[0-9]"))],
      validationMessages: numberMessages,
    );

    return AppSheetBody(
      footer: AppButton(expand: true, label: context.t.common.save, onPressed: () => unawaited(save())),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(formControl: form.nameControl, label: t.name),
            const Gap(AppSpacing.md),
            Text(t.category, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final value in PackingCategory.values)
                  AppChip(
                    label: categoryName(value),
                    selected: category.value == value,
                    onTap: () => category.value = value,
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            Row(
              children: [
                Expanded(child: number(form.amountControl, t.amount)),
                const Gap(AppSpacing.sm),
                Expanded(child: number(form.extraControl, t.extra, signed: true)),
              ],
            ),
            const Gap(AppSpacing.md),
            number(form.everyDaysControl, t.everyDays),
            const Gap(AppSpacing.lg),
            Text(t.conditions, style: context.typo.section),
            const Gap(AppSpacing.sm),
            Row(
              children: [
                Expanded(child: number(form.coldBelowControl, t.coldBelow, signed: true)),
                const Gap(AppSpacing.sm),
                Expanded(child: number(form.hotFromControl, t.hotFrom, signed: true)),
              ],
            ),
            const Gap(AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: t.rain,
                  icon: AppIcons.cloudRain,
                  selected: rain.value,
                  onTap: () => rain.value = !rain.value,
                ),
                AppChip(
                  label: t.snow,
                  icon: AppIcons.snowflake,
                  selected: snow.value,
                  onTap: () => snow.value = !snow.value,
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            number(form.minNightsControl, t.minNights),
            const Gap(AppSpacing.md),
            Text(t.tag, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tag in tags)
                  AppChip(
                    label: tag,
                    selected: !typing.value && pickedTag.value != null && sameTag(pickedTag.value!, tag),
                    onTap: () {
                      final picked = pickedTag.value;
                      pickedTag.value = !typing.value && picked != null && sameTag(picked, tag) ? null : tag;
                      typing.value = false;
                    },
                  ),
                AppChip(
                  label: t.otherTag,
                  icon: AppIcons.plus,
                  selected: typing.value,
                  onTap: () => typing.value = !typing.value,
                ),
              ],
            ),
            if (typing.value) ...[
              const Gap(AppSpacing.sm),
              ReactiveAppTextField<String>(formControl: form.tagControl, label: t.newTag),
            ],
            if (onReset != null)
              AppButton(
                label: context.t.trips.rules.reset,
                variant: AppButtonVariant.text,
                onPressed: () {
                  Navigator.of(context).pop();
                  onReset();
                },
              ),
            if (onDelete != null)
              AppButton(
                label: context.t.trips.rules.delete,
                variant: AppButtonVariant.text,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDelete();
                },
              ),
          ],
        ),
      ),
    );
  }
}
