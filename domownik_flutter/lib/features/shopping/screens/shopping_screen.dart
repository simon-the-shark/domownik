import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart" hide Store;
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/shopping_list_writer.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/parse_quantity_line.dart";
import "../../../utils/quick_command.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/masonry_columns.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/section_label.dart";
import "../../../widgets/sliver_cards.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/status_badge.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/cookidoo_repository.dart";
import "../api/shopping_repository.dart";
import "../models/shopping_group.dart";
import "../providers/selected_store_provider.dart";
import "../providers/shopping_list_provider.dart";
import "../utils/section_name.dart";
import "../widgets/shopping_item_row.dart";
import "../widgets/shopping_item_sheet.dart";
import "../widgets/stores_sheet.dart";
import "shopping_screen_fixtures.dart";

/// The shared shopping list: quick add, sections in the order of the selected store, checked items at the bottom.
class ShoppingScreen extends HookConsumerWidget {
  const ShoppingScreen({
    required this.onAddReceipt,
    required this.onCamera,
    this.addOnOpen,
    this.onAddedOnOpen,
    this.focusAddOnOpen = false,
    super.key,
  });

  /// Opens a new expense; gets the name of the selected store.
  final ValueChanged<String?> onAddReceipt;

  /// The camera button in the header: one photo, then the form for what it shows.
  final VoidCallback onCamera;

  /// Items to add once, as said to Google Assistant ("mleko i chleb"), from a `?add=` link.
  final String? addOnOpen;

  /// Called once [addOnOpen] is on the list, so the link is not applied again.
  final VoidCallback? onAddedOnOpen;

  /// Puts the cursor in the quick add field once the screen is shown (the widget's "Dodaj" button).
  final bool focusAddOnOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final quickAdd = useTextEditingController();
    final quickAddFocus = useFocusNode();
    final household = ref.watch(householdStateProvider).value;
    final repository = ref.watch(shoppingRepositoryProvider.notifier);
    final list = ref.watch(shoppingListProvider);
    final cookidoo = ref.watch(cookidooProvider).value;
    useEffect(() {
      final spoken = addOnOpen;
      if (spoken == null) return null;
      final items = [for (final line in splitSpokenList(spoken)) ?parseQuantityLine(line)];
      final writer = ref.read(shoppingListWriterProvider.notifier);
      unawaited(
        writer.add(items, source: ShoppingSource.manual).then((added) {
          if (context.mounted && added.isNotEmpty) {
            showUndoSnackbar(
              context,
              message: t.shortcuts.voice.added(n: added.length),
              onUndo: () => unawaited(writer.remove(added)),
            );
          }
          onAddedOnOpen?.call();
        }),
      );
      return null;
    }, [addOnOpen]);
    useEffect(() {
      if (focusAddOnOpen) WidgetsBinding.instance.addPostFrameCallback((_) => quickAddFocus.requestFocus());
      return null;
    }, [focusAddOnOpen]);
    // Also when the connection becomes known later (opened offline).
    final connected = cookidoo?.connected ?? false;
    useEffect(() {
      if (connected) unawaited(ref.read(cookidooProvider.notifier).sync());
      return null;
    }, [connected]);
    useOnAppLifecycleStateChange((_, state) {
      if (state == AppLifecycleState.resumed) unawaited(ref.read(cookidooProvider.notifier).syncOnResume());
    });

    // Kept for after a delete, when this screen may be gone.
    final sync = ref.watch(cookidooProvider.notifier);
    void showDeleted(List<ShoppingItem> items) {
      unawaited(sync.itemsDeleted(items));
      if (items.isEmpty || !context.mounted) return;
      showUndoSnackbar(
        context,
        message: items.length == 1 ? t.common.deleted(name: items.first.name) : t.shopping.cleared(n: items.length),
        onUndo: () => unawaited(repository.restore(items)),
      );
    }

    void addQuick(String text) {
      final item = parseQuantityLine(text);
      if (item == null) return;
      quickAdd.clear();
      quickAddFocus.requestFocus();
      unawaited(
        ref
            .read(shoppingListWriterProvider.notifier)
            .add([item], source: ShoppingSource.manual)
            .then((_) => sync.scheduleAdded()),
      );
    }

    void edit(ShoppingItem item) => unawaited(
      showAppSheet<void>(
        context,
        title: t.shopping.item.title,
        builder: (_) => ShoppingItemSheet(item: item, onDeleted: showDeleted),
      ),
    );

    final view = list.value;
    return AppScreen(
      title: t.shopping.title,
      subtitle: view == null ? null : t.shopping.summary(toBuy: view.toBuyCount, checked: view.checked.length),
      onRefresh: connected ? () => ref.read(cookidooProvider.notifier).sync() : null,
      trailing: [
        if (cookidoo case CookidooStatus(connected: true, error: _?))
          StatusBadge(label: t.shopping.cookidoo.offline, tone: StatusTone.warning),
        AppIconButton(icon: AppIcons.camera, tooltip: t.common.camera, onPressed: onCamera, filled: true),
      ],
      sideFirst: true,
      side: [
        SliverToBoxAdapter(
          child: _StoreCard(
            store: ref.watch(selectedStoreProvider),
            onTap: () => unawaited(
              showAppSheet<void>(context, title: t.shopping.stores.title, builder: (_) => const StoresSheet()),
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: AppTextField(
            controller: quickAdd,
            focusNode: quickAddFocus,
            hint: t.shopping.quickAddHint,
            textInputAction: TextInputAction.done,
            onSubmitted: addQuick,
            suffix: Pressable(
              onTap: () => addQuick(quickAdd.text),
              shape: AppShapes.pill,
              semanticLabel: t.shopping.quickAddLabel,
              child: Icon(AppIcons.plus, size: AppSizes.icon, color: context.appColors.cobalt),
            ),
          ),
        ),
        const SliverGap(AppSpacing.lg),
      ],
      slivers: [
        ...switch (list) {
          AsyncError(:final error, :final stackTrace) => [SliverErrorView(error, stackTrace: stackTrace)],
          AsyncData(:final value) when value.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(message: t.shopping.empty, icon: AppIcons.basket),
            ),
          ],
          AsyncData(:final value) => _sections(
            context,
            value,
            household,
            onChecked: (group, checked) => unawaited(
              repository.setChecked(group.items, checked: checked).then((_) {
                if (group.items.any((item) => item.cookidooId != null)) ref.read(cookidooProvider.notifier).schedule();
              }),
            ),
            onEdit: edit,
            onAddReceipt: () => onAddReceipt(ref.read(selectedStoreProvider)?.name),
            onClearChecked: () => unawaited(repository.clearChecked().then(showDeleted)),
          ),
          _ => [
            SliverToBoxAdapter(
              child: Skeletonizer(
                child: MasonryColumns(
                  children: [
                    for (final (section, groups) in shoppingScreenFixture.sections)
                      _SectionCard(
                        title: sectionName(section),
                        groups: groups,
                        household: null,
                        onChecked: (_, _) {},
                        onEdit: (_) {},
                      ),
                  ],
                ),
              ),
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    ShoppingListView view,
    HouseholdState? household, {
    required void Function(ShoppingGroup group, bool checked) onChecked,
    required ValueChanged<ShoppingItem> onEdit,
    required VoidCallback onAddReceipt,
    required VoidCallback onClearChecked,
  }) {
    final t = context.t.shopping;
    return [
      if (view.sections.isNotEmpty)
        SliverCards(
          spacing: AppSpacing.md,
          children: [
            for (final (section, groups) in view.sections)
              _SectionCard(
                key: ValueKey(section),
                title: sectionName(section),
                groups: groups,
                household: household,
                onChecked: onChecked,
                onEdit: onEdit,
              ),
          ],
        ),
      if (view.checked.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: _SectionCard(
            title: t.checkedSection,
            groups: view.checked,
            household: household,
            onChecked: onChecked,
            onEdit: onEdit,
          ),
        ),
        const SliverGap(AppSpacing.md),
      ],
      SliverToBoxAdapter(
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(
              label: t.addReceipt,
              icon: AppIcons.receipt,
              variant: AppButtonVariant.soft,
              onPressed: onAddReceipt,
            ),
            AppButton(
              label: t.clearChecked,
              variant: AppButtonVariant.outlined,
              onPressed: view.checked.isEmpty ? null : onClearChecked,
            ),
          ],
        ),
      ),
    ];
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store, required this.onTap});

  final Store? store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.shopping;
    final c = context.appColors;
    final store = this.store;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      semanticLabel: store?.name ?? t.noStore,
      child: Row(
        children: [
          Icon(AppIcons.storefront, size: AppSizes.icon, color: c.cobalt),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(store?.name ?? t.noStore, style: context.typo.bodyStrong),
                Text(store == null ? t.noStoreHint : t.storeOrderHint, style: context.typo.secondary),
              ],
            ),
          ),
          Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.inkMuted),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.groups,
    required this.household,
    required this.onChecked,
    required this.onEdit,
    super.key,
  });

  final String title;
  final IList<ShoppingGroup> groups;
  final HouseholdState? household;
  final void Function(ShoppingGroup group, bool checked) onChecked;
  final ValueChanged<ShoppingItem> onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel(title)),
              Text("${groups.length}", style: context.typo.caption.copyWith(color: c.inkMuted)),
            ],
          ),
          for (final (index, group) in groups.indexed) ...[
            if (index > 0) Container(height: AppSizes.hairline, color: c.line),
            ShoppingItemRow(
              key: ValueKey((group.name, group.unit)),
              group: group,
              household: household,
              onChecked: (checked) => onChecked(group, checked),
              onEdit: onEdit,
            ),
          ],
        ],
      ),
    );
  }
}
