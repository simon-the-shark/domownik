import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/card_header.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/diabetyk24_repository.dart";
import "../models/diabetyk24_status.dart";
import "../models/imported_supply.dart";
import "../utils/diabetyk24_proposals.dart";
import "../utils/diabetyk24_setup.dart";

/// Diabetyk24 orders in the diabetes section. Signed out, it offers to connect the account. Connected, it says which
/// diabetes supplies the last check added to the cabinet by itself; other products of recent orders (and supplies the
/// person removed) are offered as new supplies, already filled in from the orders (wear time, pieces left, next
/// purchase), to add with one tap; lines of known supplies are offered as purchases.
class Diabetyk24Card extends HookConsumerWidget {
  const Diabetyk24Card({
    required this.supplies,
    required this.purchases,
    required this.onConnect,
    required this.onRecord,
    required this.onRecordAll,
    required this.onAddSupplies,
    super.key,
  });

  final List<Medicine> supplies;
  final IList<MedicinePurchase> purchases;

  /// Opens the sign-in WebView.
  final VoidCallback onConnect;

  /// Opens the purchase sheet filled from the order line.
  final ValueChanged<Diabetyk24Proposal> onRecord;

  /// Records these order lines of known supplies as they are.
  final Future<void> Function(List<({UuidValue medicineId, ImportedPurchase purchase})> lines) onRecordAll;

  /// Adds the ticked new supplies with their purchases.
  final Future<void> Function(List<SupplySetup> setups) onAddSupplies;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.medicine.diabetyk24;
    final status = ref.watch(diabetyk24Provider).value;
    final notifier = ref.watch(diabetyk24Provider.notifier);
    final action = useAsyncAction();
    // Checks the orders when the cabinet opens, at most once a day (Diabetyk24Config.refreshInterval).
    useEffect(() {
      unawaited(notifier.refresh());
      return null;
    }, const []);
    if (status == null) return const SizedBox.shrink();

    // Skipped by mistake, the lines come back with "Cofnij".
    Future<void> skip(List<String> refs) async {
      await notifier.dismiss(refs);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.skipped(n: refs.length),
        onUndo: () => unawaited(notifier.undismiss(refs)),
      );
    }

    final header = CardHeader(icon: AppIcons.storefront, title: t.title);

    if (!status.connected) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            const Gap(AppSpacing.xs),
            Text(t.hint, style: context.typo.secondary),
            const Gap(AppSpacing.md),
            AppButton(
              label: t.connect,
              icon: AppIcons.plugsConnected,
              variant: AppButtonVariant.soft,
              onPressed: onConnect,
            ),
          ],
        ),
      );
    }

    final proposals = diabetyk24Proposals(
      orders: status.orders.unlock,
      purchases: purchases,
      supplies: supplies,
      dismissed: status.dismissed,
    );
    final drafts = diabetyk24SupplyDrafts(proposals);
    final known = proposals.where((proposal) => proposal.medicine != null).toList();
    final checkedAt = status.checkedAt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const Gap(AppSpacing.sm),
          switch (status.problem) {
            Diabetyk24Problem.signedOut => Text(t.signedOut, style: context.typo.bodyStrong),
            Diabetyk24Problem.unreachable => Text(t.unreachable, style: context.typo.secondary),
            null when proposals.isEmpty => Text(t.noNewOrders, style: context.typo.secondary),
            null => const SizedBox.shrink(),
          },
          if (status.added.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(t.autoAdded(names: status.added.join(", ")), style: context.typo.body),
            const Gap(AppSpacing.sm),
          ],
          if (drafts.isNotEmpty) ...[
            _SetupSection(
              drafts: drafts,
              first: supplies.isEmpty,
              busy: action.busy,
              onAdd: (setups) => unawaited(action.run(() => onAddSupplies(setups))),
            ),
            if (known.isNotEmpty) const Gap(AppSpacing.lg),
          ],
          if (known.isNotEmpty) ...[
            Text(t.newOrders(n: known.length), style: context.typo.secondary),
            for (final proposal in known) ...[
              const Gap(AppSpacing.md),
              _ProposalRow(
                proposal: proposal,
                onRecord: () => onRecord(proposal),
                onSkip: () => unawaited(action.run(() => skip([proposal.ref]))),
              ),
            ],
            if (known.length > 1) ...[
              const Gap(AppSpacing.md),
              AppButton(
                label: t.recordAll(n: known.length),
                icon: AppIcons.listChecks,
                variant: AppButtonVariant.soft,
                expand: true,
                onPressed: action.busy
                    ? null
                    : () => unawaited(
                        action.run(
                          () => onRecordAll([
                            for (final proposal in known)
                              (
                                medicineId: proposal.medicine!.id!,
                                purchase: importedPurchase(proposal, wearDays: proposal.medicine!.wearDays),
                              ),
                          ]),
                        ),
                      ),
              ),
            ],
          ],
          const Gap(AppSpacing.md),
          if (checkedAt != null)
            Text(t.checkedAt(when: formatRelativeDay(dateOnly(checkedAt))), style: context.typo.caption),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (status.problem == Diabetyk24Problem.signedOut)
                AppButton(
                  label: t.signInAgain,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: onConnect,
                )
              else
                AppButton(
                  label: t.checkNow,
                  icon: AppIcons.arrowsClockwise,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: action.busy ? null : () => unawaited(action.run(() => notifier.refresh(force: true))),
                ),
              if (proposals.length > 1 || drafts.isNotEmpty)
                AppButton(
                  label: t.skipAll,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: action.busy
                      ? null
                      : () => unawaited(action.run(() => skip([for (final proposal in proposals) proposal.ref]))),
                ),
              AppButton(
                label: t.disconnect,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: action.busy ? null : () => unawaited(action.run(notifier.disconnect)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({required this.proposal, required this.onRecord, required this.onSkip});

  final Diabetyk24Proposal proposal;
  final VoidCallback onRecord;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.diabetyk24;
    final order = proposal.order;
    final units = proposal.item.units;
    final detail = units == null
        ? t.orderDetail(number: order.number, day: formatDay(order.placedOn))
        : t.orderDetailUnits(number: order.number, day: formatDay(order.placedOn), n: units);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(proposal.item.name, style: context.typo.bodyStrong),
        Text(detail, style: context.typo.secondary),
        if (proposal.medicine case final medicine?)
          Text(
            t.matches(
              name: medicine.name,
              coverage: t.coverage(n: importedPurchase(proposal).coverageDays),
            ),
            style: context.typo.caption,
          ),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            AppButton(
              label: context.t.medicine.purchase.title,
              size: AppButtonSize.small,
              variant: AppButtonVariant.soft,
              onPressed: onRecord,
            ),
            AppButton(label: t.skip, size: AppButtonSize.small, variant: AppButtonVariant.text, onPressed: onSkip),
          ],
        ),
      ],
    );
  }
}

/// New supplies worked out from the orders, each with a tick (diabetes supplies ticked to begin with), and one
/// button that adds the ticked ones.
class _SetupSection extends HookWidget {
  const _SetupSection({required this.drafts, required this.first, required this.busy, required this.onAdd});

  final List<SupplyDraft> drafts;

  /// The cabinet has no supplies yet.
  final bool first;
  final bool busy;
  final ValueChanged<List<SupplySetup>> onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.diabetyk24;
    // Drafts the person ticked or unticked; the rest keep their default.
    final toggled = useState<ISet<String>>(const ISetConst({}));
    bool ticked(SupplyDraft draft) => (draft.type != null) != toggled.value.contains(draft.key);
    final chosen = drafts.where(ticked).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(first ? t.setupTitleFirst : t.setupTitle, style: context.typo.bodyStrong),
        const Gap(AppSpacing.xxs),
        Text(t.setupHint, style: context.typo.secondary),
        const Gap(AppSpacing.sm),
        for (final draft in drafts)
          _DraftRow(
            draft: draft,
            ticked: ticked(draft),
            onChanged: (_) => toggled.value = toggled.value.contains(draft.key)
                ? toggled.value.remove(draft.key)
                : toggled.value.add(draft.key),
          ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: t.setupAdd(n: chosen.length),
          icon: AppIcons.plus,
          expand: true,
          onPressed: chosen.isEmpty || busy ? null : () => onAdd([for (final draft in chosen) draft.setup]),
        ),
      ],
    );
  }
}

/// A new supply worked out from the orders: tick to add it. Shows what the app filled in.
class _DraftRow extends StatelessWidget {
  const _DraftRow({required this.draft, required this.ticked, required this.onChanged});

  final SupplyDraft draft;
  final bool ticked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.diabetyk24;
    final setup = draft.setup;
    final stock = setup.stock;
    final wear = setup.wearDays;
    final next = setup.nextPurchaseOn;
    final facts = [
      if (stock != null) t.draftStock(n: stock),
      if (wear != null) t.draftWear(n: wear),
      if (next != null && draft.type != null) t.draftNext(day: formatDay(next)),
    ];
    final newest = draft.lines.first;
    final units = newest.item.units;
    final source = units == null
        ? t.orderDetail(number: newest.order.number, day: formatDay(newest.order.placedOn))
        : t.orderDetailUnits(number: newest.order.number, day: formatDay(newest.order.placedOn), n: units);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCheckbox(value: ticked, onChanged: onChanged, semanticLabel: setup.name),
        const Gap(AppSpacing.xs),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(setup.name, style: context.typo.bodyStrong),
                if (facts.isNotEmpty) Text(facts.join(t.separator), style: context.typo.secondary),
                Text(draft.type == null ? t.notSupply : source, style: context.typo.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
