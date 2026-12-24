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
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/validate_form.dart";
import "../../../utils/whole_number_validator.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/trips_repository.dart";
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
                  notTag: row.notTag ?? "",
                ),
        ),
      ),
      null,
      null,
    );
    final category = useState(row?.category ?? PackingCategory.other);
    final rain = useState(row?.rain ?? false);
    final tag = _useTagChoice(row?.tag, tags);
    final notTag = _useTagChoice(row?.notTag, tags);
    final snow = useState(row?.snow ?? false);
    final numberMessages = {WholeNumberValidator.key: (_) => t.number};
    final onReset = this.onReset;
    final onDelete = this.onDelete;

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      final now = clock.now().toUtc();
      final base = switch (rule) {
        final rule? => ownRuleRow(rule, memberId, now),
        null => PackingRule(name: "", category: category.value, amount: 1, memberId: memberId, updatedAt: now),
      };
      final tagValue = tag.value(model.tag);
      final notTagValue = notTag.value(model.notTag);
      final saved = base.copyWith(
        name: model.name.trim(),
        category: category.value,
        amount: parseWholeNumber(model.amount) ?? 1,
        everyDays: parseWholeNumber(model.everyDays),
        extra: parseWholeNumber(model.extra) ?? 0,
        coldBelow: parseWholeNumber(model.coldBelow),
        hotFrom: parseWholeNumber(model.hotFrom),
        minNights: parseWholeNumber(model.minNights),
        tag: tagValue,
        notTag: notTagValue,
        rain: rain.value,
        snow: snow.value,
        enabled: true,
      );
      await ref.read(tripsRepositoryProvider.notifier).saveRule(saved, before: row);
      if (context.mounted) Navigator.of(context).pop();
    });

    Widget number(FormControl<String> control, String label, {bool signed = false}) => ReactiveAppTextField<String>(
      formControl: control,
      label: label,
      keyboardType: TextInputType.numberWithOptions(signed: signed),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(signed ? "[-−0-9]" : "[0-9]"))],
      validationMessages: numberMessages,
    );

    return AppSheetBody(
      footer: AppButton(expand: true, label: context.t.common.save, onPressed: save),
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
            _TagPicker(label: t.tag, tags: tags, choice: tag, control: form.tagControl),
            const Gap(AppSpacing.md),
            _TagPicker(label: t.notTag, tags: tags, choice: notTag, control: form.notTagControl),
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

/// A tag picked from the list, or one typed into a field instead.
class _TagChoice {
  _TagChoice(this.picked, this.typing);

  /// A tag from the list, or null.
  final ValueNotifier<String?> picked;

  /// A new tag is typed into the field instead.
  final ValueNotifier<bool> typing;

  bool isPicked(String tag) => !typing.value && picked.value != null && _sameTag(picked.value!, tag);

  void toggle(String tag) {
    picked.value = isPicked(tag) ? null : tag;
    typing.value = false;
  }

  /// The chosen tag, with [typed] the text of the field; null for none.
  String? value(String typed) {
    final tag = typing.value ? typed.trim() : picked.value ?? "";
    return tag.isEmpty ? null : tag;
  }
}

bool _sameTag(String a, String b) => a.toLowerCase() == b.toLowerCase();

/// Starts at [stored]: picked when it is one of [tags], else typed.
_TagChoice _useTagChoice(String? stored, List<String> tags) {
  final known = switch (stored) {
    final tag? when tags.any((own) => _sameTag(own, tag)) => tag,
    _ => null,
  };
  return _TagChoice(useState(known), useState(stored != null && known == null));
}

/// The chips of [tags], one at most picked, and "Inny" for a new one typed into [control].
class _TagPicker extends StatelessWidget {
  const _TagPicker({required this.label, required this.tags, required this.choice, required this.control});

  final String label;
  final List<String> tags;
  final _TagChoice choice;
  final FormControl<String> control;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.rules.sheet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final tag in tags)
              AppChip(label: tagLabel(tag), selected: choice.isPicked(tag), onTap: () => choice.toggle(tag)),
            AppChip(
              label: t.otherTag,
              icon: AppIcons.plus,
              selected: choice.typing.value,
              onTap: () => choice.typing.value = !choice.typing.value,
            ),
          ],
        ),
        if (choice.typing.value) ...[
          const Gap(AppSpacing.sm),
          ReactiveAppTextField<String>(formControl: control, label: t.newTag),
        ],
      ],
    );
  }
}
