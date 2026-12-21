import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../core/assistant.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/assistant_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/packing_provider.dart";
import "../api/trips_provider.dart";
import "../api/trips_repository.dart";
import "../models/rule_change.dart";
import "../models/trip_view.dart";
import "../utils/packing.dart";
import "../utils/trip_labels.dart";
import "../widgets/rule_sheet.dart";
import "../widgets/rules_assistant_sheet.dart";

/// My packing rules: the built-in ones (mine to change or switch off, the other person keeps theirs) and my own.
/// Nothing has to be set here; "Zawsze tak" on a list lands here too.
class PackingRulesScreen extends ConsumerWidget {
  const PackingRulesScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.rules;
    final texts = context.t.trips.assistant;
    final me = ref.watch(householdStateProvider).value?.me?.id;
    final rows = ref.watch(packingRulesProvider);
    final repository = ref.watch(tripsRepositoryProvider.notifier);
    final assistant = ref.watch(assistantProvider).value;
    final effective = me == null
        ? const <EffectiveRule>[]
        : effectiveRules(rows.value ?? const IListConst<PackingRule>([]), me, builtInName);

    void open(EffectiveRule? rule) {
      if (me == null) return;
      final row = rule?.rule;
      final mineChanged = rule != null && rule.builtIn && row?.id != null && row?.memberId == me;
      final own = rule != null && !rule.builtIn;
      unawaited(
        showAppSheet<void>(
          context,
          title: rule == null ? t.sheet.newTitle : t.sheet.editTitle,
          builder: (_) => RuleSheet(
            rule: rule,
            memberId: me,
            tags: tagChoices(rows.value ?? const IListConst<PackingRule>([]), me, [
              for (final view in ref.read(tripsProvider).value ?? const IListConst<TripView>([]))
                ...tripTags(view.trip),
            ]),
            onReset: mineChanged ? () => unawaited(repository.deleteRule(row!)) : null,
            onDelete: own
                ? () async {
                    await repository.deleteRule(row!);
                    if (!context.mounted) return;
                    showUndoSnackbar(
                      context,
                      message: context.t.common.deleted(name: row.name),
                      onUndo: () => unawaited(repository.restoreRule(row)),
                    );
                  }
                : null,
          ),
        ),
      );
    }

    void toggle(EffectiveRule rule, bool enabled) {
      if (me == null) return;
      unawaited(repository.saveRule(ownRuleRow(rule, me, clock.now().toUtc()).copyWith(enabled: enabled)));
    }

    Future<void> askAssistant(Assistant assistant, UuidValue me) async {
      final trips = ref.read(tripsProvider).value ?? const IListConst<TripView>([]);
      final tags = {for (final view in trips) ...tripTags(view.trip)}.toList();
      final changes = await showAppSheet<List<RuleChange>>(
        context,
        title: texts.title,
        builder: (_) => RulesAssistantSheet(assistant: assistant, rules: effective, tags: tags, memberId: me),
      );
      if (changes == null || changes.isEmpty) return;
      final saved = [for (final change in changes) await repository.saveRule(change.after)];
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: texts.applied(n: saved.length),
        onUndo: () => unawaited(() async {
          for (final (index, change) in changes.indexed) {
            final row = saved[index];
            // A new row (an own rule, or this person's first change of a built-in one) goes away; a changed row gets
            // its old values back.
            if (change.after.id == null) {
              await repository.deleteRule(row);
            } else if (change.before case final before?) {
              await repository.saveRule(before.rule.copyWith(updatedAt: clock.now().toUtc()));
            }
          }
        }()),
      );
    }

    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      trailing: [
        if (assistant != null && me != null)
          AppIconButton(
            icon: AppIcons.sparkle,
            tooltip: texts.button,
            onPressed: () => unawaited(askAssistant(assistant, me)),
          ),
        AppIconButton(icon: AppIcons.plus, tooltip: t.add, onPressed: () => open(null)),
      ],
      slivers: [
        SliverToBoxAdapter(child: Text(t.hint, style: context.typo.secondary)),
        const SliverGap(AppSpacing.md),
        if (rows case AsyncError(:final error, :final stackTrace))
          SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))
        else if (me != null)
          for (final (category, rules) in _byCategory(effective)) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  categoryName(category).toUpperCase(),
                  style: context.typo.caption.copyWith(color: context.appColors.inkMuted),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    for (final rule in rules)
                      _RuleRow(
                        key: ValueKey(rule.key),
                        rule: rule,
                        onTap: () => open(rule),
                        onEnabled: (enabled) => toggle(rule, enabled),
                      ),
                  ],
                ),
              ),
            ),
            const SliverGap(AppSpacing.md),
          ],
      ],
    );
  }

  static List<(PackingCategory, List<EffectiveRule>)> _byCategory(List<EffectiveRule> rules) => [
    for (final category in PackingCategory.values)
      if (rules.where((rule) => rule.rule.category == category).toList() case final inCategory
          when inCategory.isNotEmpty)
        (category, inCategory),
  ];
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.rule, required this.onTap, required this.onEnabled, super.key});

  final EffectiveRule rule;
  final VoidCallback onTap;
  final ValueChanged<bool> onEnabled;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.rules;
    final c = context.appColors;
    final row = rule.rule;
    final conditions = ruleConditionsLabel(row);
    final count = ruleCountLabel(row);
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Row(
          children: [
            AppCheckbox(value: row.enabled, onChanged: onEnabled, semanticLabel: row.name),
            const Gap(AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.name, style: context.typo.body.copyWith(color: row.enabled ? null : c.inkMuted)),
                  Text(
                    [count, if (conditions.isNotEmpty) conditions].join(" · "),
                    style: context.typo.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            if (!row.enabled)
              StatusBadge(label: t.off, tone: StatusTone.neutral)
            else if (!rule.builtIn)
              StatusBadge(label: t.own, tone: StatusTone.cobalt)
            else if (rule.changed)
              StatusBadge(label: t.changed, tone: StatusTone.info),
          ],
        ),
      ),
    );
  }
}
