import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart" hide Store;
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/stores_repository.dart";
import "../providers/selected_store_provider.dart";
import "../utils/section_name.dart";
import "../utils/section_order.dart";

/// Pick the store you're in, add one, and drag its sections into the order of your route.
class StoresSheet extends HookConsumerWidget {
  const StoresSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.shopping.stores;
    final c = context.appColors;
    final stores = ref.watch(storesRepositoryProvider).value ?? const IListConst<Store>([]);
    final selected = ref.watch(selectedStoreProvider);
    final repository = ref.watch(storesRepositoryProvider.notifier);
    final name = useTextEditingController();
    final order = useState(decodeSectionOrder(selected?.sectionOrder));
    useEffect(() {
      order.value = decodeSectionOrder(selected?.sectionOrder);
      return null;
    }, [selected?.id, selected?.sectionOrder]);

    final addStore = useSave(() async {
      if (name.text.trim().isEmpty) return;
      final store = await repository.create(name.text);
      if (!context.mounted) return;
      name.clear();
      ref.read(selectedStoreProvider.notifier).select(store);
    });

    final deleteStore = useSave(() async {
      if (selected == null) return;
      final deleted = await repository.delete(selected);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: deleted.name),
        onUndo: () => unawaited(repository.restore(deleted)),
      );
    });

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final store in stores)
            Pressable(
              onTap: () => ref.read(selectedStoreProvider.notifier).select(store),
              shape: AppShapes.rounded(AppRadius.sm),
              semanticLabel: store.name,
              child: SizedBox(
                height: AppSizes.row,
                child: Row(
                  children: [
                    Icon(AppIcons.storefront, size: AppSizes.icon, color: c.inkMuted),
                    const Gap(AppSpacing.md),
                    Expanded(child: Text(store.name, style: context.typo.bodyStrong)),
                    if (store.id == selected?.id) Icon(AppIcons.check, size: AppSizes.icon, color: c.cobalt),
                  ],
                ),
              ),
            ),
          const Gap(AppSpacing.sm),
          AppTextField(
            controller: name,
            label: t.newStore,
            hint: t.nameHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => addStore(),
            suffix: Pressable(
              onTap: addStore,
              shape: AppShapes.pill,
              semanticLabel: context.t.common.add,
              child: Icon(AppIcons.plus, size: AppSizes.icon, color: c.cobalt),
            ),
          ),
          if (selected != null) ...[
            const Gap(AppSpacing.xl),
            Text(t.orderTitle, style: context.typo.section),
            const Gap(AppSpacing.xs),
            Text(t.orderHint, style: context.typo.secondary),
            const Gap(AppSpacing.sm),
            ReorderableList(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.value.length,
              onReorderItem: (from, to) {
                final next = [...order.value];
                next.insert(to, next.removeAt(from));
                order.value = next;
                unawaited(repository.saveOrder(selected, next));
              },
              itemBuilder: (context, index) {
                final section = order.value[index];
                return ReorderableDragStartListener(
                  key: ValueKey(section),
                  index: index,
                  child: ColoredBox(
                    color: c.surface,
                    child: SizedBox(
                      height: AppSizes.row,
                      child: Row(
                        children: [
                          Icon(AppIcons.dotsSixVertical, size: AppSizes.icon, color: c.inkMuted),
                          const Gap(AppSpacing.md),
                          Expanded(child: Text(sectionName(section), style: context.typo.body)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const Gap(AppSpacing.md),
            AppButton(
              label: t.deleteStore,
              icon: AppIcons.trash,
              variant: AppButtonVariant.text,
              onPressed: deleteStore,
            ),
          ],
        ],
      ),
    );
  }
}
