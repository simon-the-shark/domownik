import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/assistant_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/assistant.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/assistant_problem.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_text_field.dart";
import "../models/rule_change.dart";
import "../utils/packing.dart";
import "../utils/rules_assistant.dart";
import "../utils/trip_labels.dart";

/// The rules assistant: the person writes what to change, the assistant on the server proposes changes, the person ticks
/// the ones to keep. Pops with the accepted changes; nothing is saved here.
class RulesAssistantSheet extends HookConsumerWidget {
  const RulesAssistantSheet({
    required this.assistant,
    required this.rules,
    required this.tags,
    required this.memberId,
    super.key,
  });

  final Assistant assistant;

  /// The person's rules, as on the rules screen.
  final List<EffectiveRule> rules;

  /// Tags of the household's trips, so a new rule uses one that exists.
  final List<String> tags;
  final UuidValue memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.assistant;
    final request = useTextEditingController();
    final text = useValueListenable(request).text.trim();
    final proposal = useState<RulesProposal?>(null);
    final selected = useState<Set<int>>(const {});
    // Answered requests, so a correction ("a jednak trzy") is read together with what it corrects.
    final earlier = useRef(const <String>[]);
    final asking = useAsyncAction();

    Future<void> propose() => asking.run(() async {
      final answer = await proposeRuleChanges(
        assistant,
        request: text,
        rules: rules,
        tags: tags,
        memberId: memberId,
        now: clock.now().toUtc(),
        previous: proposal.value?.changes ?? const [],
        earlier: earlier.value,
      );
      if (!context.mounted) return;
      earlier.value = [
        ...earlier.value.where((said) => said != text),
        text,
      ].reversed.take(AssistantConfig.maxEarlierRequests).toList().reversed.toList();
      proposal.value = answer;
      selected.value = {for (var i = 0; i < answer.changes.length; i++) i};
    });

    final changes = proposal.value?.changes ?? const <RuleChange>[];
    final chosen = [
      for (final (index, change) in changes.indexed)
        if (selected.value.contains(index)) change,
    ];
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          AppTextField(
            controller: request,
            label: t.requestLabel,
            hint: t.requestHint,
            maxLines: 4,
            minLines: 2,
            enabled: !asking.busy,
          ),
          const Gap(AppSpacing.sm),
          AppButton(
            label: proposal.value == null ? t.propose : t.again,
            icon: AppIcons.sparkle,
            variant: proposal.value == null ? AppButtonVariant.primary : AppButtonVariant.soft,
            expand: true,
            onPressed: text.isEmpty || asking.busy ? null : () => unawaited(propose()),
          ),
          if (asking.busy) ...[
            const Gap(AppSpacing.sm),
            Text(t.thinking, style: context.typo.secondary),
          ] else if (asking.error case final error?) ...[
            const Gap(AppSpacing.sm),
            Text(switch (assistantProblemOf(error)) {
              AssistantProblem.offline => t.offline,
              AssistantProblem.notConfigured => t.notConfigured,
              AssistantProblem.limit => t.limit,
              AssistantProblem.failed => t.failed,
            }, style: context.typo.secondary),
          ] else if (proposal.value case final answer?) ...[
            const Gap(AppSpacing.md),
            if (answer.reply case final reply?) ...[Text(reply, style: context.typo.body), const Gap(AppSpacing.sm)],
            if (changes.isEmpty)
              Text(t.nothing, style: context.typo.secondary)
            else ...[
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    for (final (index, change) in changes.indexed)
                      _ChangeRow(
                        change: change,
                        selected: selected.value.contains(index),
                        onSelected: (value) =>
                            selected.value = value ? {...selected.value, index} : ({...selected.value}..remove(index)),
                      ),
                  ],
                ),
              ),
              const Gap(AppSpacing.md),
              AppButton(
                label: t.apply(n: chosen.length),
                expand: true,
                onPressed: chosen.isEmpty ? null : () => Navigator.of(context).pop(chosen),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.change, required this.selected, required this.onSelected});

  final RuleChange change;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.assistant;
    final c = context.appColors;
    final rule = change.after;
    final before = change.before?.rule;
    String describe(PackingRule rule) =>
        [ruleCountLabel(rule), if (ruleConditionsLabel(rule) case final text when text.isNotEmpty) text].join(" · ");
    final action = switch (change.action) {
      RuleAction.add => t.actions.add,
      RuleAction.change => t.actions.change,
      RuleAction.disable => t.actions.disable,
      RuleAction.enable => t.actions.enable,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCheckbox(value: selected, onChanged: onSelected, semanticLabel: "$action: ${rule.name}"),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("$action: ${rule.name}", style: context.typo.bodyStrong),
                Text(
                  "${categoryName(rule.category)} · ${describe(rule)}",
                  style: context.typo.caption.copyWith(color: c.inkMuted),
                ),
                if (change.action == RuleAction.change && before != null)
                  Text(
                    t.before(value: "${before.name} · ${describe(before)}"),
                    style: context.typo.caption.copyWith(color: c.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
