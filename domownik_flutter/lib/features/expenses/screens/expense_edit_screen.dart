import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/currency_config.dart";
import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/text_scanner.dart";
import "../../../hooks/use_ai_review.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../hooks/use_single_run.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/person_slot.dart";
import "../../../models/scanned_photo.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/bank_transactions_provider.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../providers/month_expenses_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/ai_review.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_duplicates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../utils/personal_expense.dart";
import "../../../utils/review_field.dart";
import "../../../widgets/ai_review_card.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/exchange_rate_provider.dart";
import "../api/expense_by_id_provider.dart";
import "../api/expense_items_provider.dart";
import "../api/expenses_writer.dart";
import "../api/split_schemes_provider.dart";
import "../api/store_history_provider.dart";
import "../models/expense_form.dart";
import "../models/receipt_line.dart";
import "../utils/convert_currency.dart";
import "../utils/receipt_review.dart";
import "../utils/receipt_text.dart";
import "../utils/scheme_summary.dart";
import "../utils/store_hints.dart";
import "../widgets/currency_field.dart";
import "../widgets/line_sheet.dart";
import "../widgets/payer_split_fields.dart";
import "../widgets/receipt_lines.dart";
import "../widgets/scheme_name_sheet.dart";

/// New expense (no [id]; [store] pre-filled from the shopping list) or editing an existing one.
class ExpenseEditScreen extends ConsumerWidget {
  const ExpenseEditScreen({
    required this.id,
    required this.store,
    required this.scanOnOpen,
    required this.onDone,
    this.inboxId,
    this.bankTransactionId,
    super.key,
  });

  final UuidValue? id;
  final String? store;

  /// A new expense filled from a message of the household e-mail ("Do przejrzenia").
  final String? inboxId;

  /// A new expense filled from a payment read from the household's bank ("Do przejrzenia").
  final String? bankTransactionId;

  /// A new expense opened from the camera button starts by photographing the receipt.
  final bool scanOnOpen;

  /// Called after saving, deleting or cancelling.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final t = context.t;
    final close = AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onDone);
    if (id == null) {
      final inboxId = this.inboxId;
      final bankId = bankTransactionId;
      if (bankId != null) {
        return switch (ref.watch(bankTransactionProvider(bankId))) {
          AsyncData(:final value) => _ExpenseEditForm(
            key: ValueKey(bankId),
            expense: null,
            items: const [],
            store: null,
            scanOnOpen: false,
            bank: value,
            onDone: onDone,
          ),
          AsyncError(:final error, :final stackTrace) => AppScreen(
            title: t.expenses.edit.newTitle,
            leading: close,
            slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
          ),
          _ => AppScreen(title: t.expenses.edit.newTitle, leading: close, slivers: const []),
        };
      }
      if (inboxId == null) {
        return _ExpenseEditForm(expense: null, items: const [], store: store, scanOnOpen: scanOnOpen, onDone: onDone);
      }
      return switch (ref.watch(inboxDocumentProvider(inboxId))) {
        AsyncData(:final value) => _ExpenseEditForm(
          key: ValueKey(inboxId),
          expense: null,
          items: const [],
          store: null,
          scanOnOpen: false,
          inbox: value,
          onDone: onDone,
        ),
        AsyncError(:final error, :final stackTrace) => AppScreen(
          title: t.expenses.edit.newTitle,
          leading: close,
          slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
        ),
        _ => AppScreen(title: t.expenses.edit.newTitle, leading: close, slivers: const []),
      };
    }
    final items = ref.watch(expenseItemsProvider(id));
    return switch (ref.watch(expenseByIdProvider(id))) {
      AsyncData(value: final expense?)
          when items.hasValue && isPartnerPersonal(expense, ref.watch(householdStateProvider).value) =>
        AppScreen(
          title: t.expenses.edit.editTitle,
          leading: close,
          slivers: [SliverToBoxAdapter(child: Text(t.expenses.personal.hidden, style: context.typo.body))],
        ),
      AsyncData(value: final expense?) when items.hasValue => _ExpenseEditForm(
        key: ValueKey(id),
        expense: expense,
        items: items.requireValue,
        store: null,
        scanOnOpen: false,
        onDone: onDone,
      ),
      AsyncData() => AppScreen(
        title: t.expenses.edit.editTitle,
        leading: close,
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(message: t.expenses.edit.notFound, icon: AppIcons.receipt),
          ),
        ],
      ),
      AsyncError(:final error, :final stackTrace) => AppScreen(
        title: t.expenses.edit.editTitle,
        leading: close,
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      ),
      _ => AppScreen(title: t.expenses.edit.editTitle, leading: close, slivers: const []),
    };
  }
}

class _ExpenseEditForm extends HookConsumerWidget {
  const _ExpenseEditForm({
    required this.expense,
    required this.items,
    required this.store,
    required this.scanOnOpen,
    required this.onDone,
    this.inbox,
    this.bank,
    super.key,
  });

  final Expense? expense;

  /// The household e-mail message this new expense is made from.
  final InboxDocument? inbox;

  /// The bank payment this new expense is made from.
  final BankTransaction? bank;

  /// The receipt lines saved with [expense].
  final List<ExpenseItem> items;
  final String? store;
  final bool scanOnOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final expense = this.expense;
    final inbox = this.inbox;
    final bank = this.bank;
    final bankForeign = bank != null && bank.currency != CurrencyConfig.home;
    // Shops go to the store field (its history suggests the split); bills and the rest to the title.
    final bankIsShop = switch (bank?.category) {
      ExpenseCategory.groceries || ExpenseCategory.cosmetics || ExpenseCategory.clothes || ExpenseCategory.home => true,
      _ => false,
    };
    final inboxForeign = inbox?.currency != null && inbox?.currency != CurrencyConfig.home;
    final household = ref.watch(householdStateProvider).value;
    final history = ref.watch(storeHistoryProvider).value ?? const IListConst<Expense>([]);
    final schemes = ref.watch(splitSchemesProvider).value ?? const IListConst<SplitScheme>([]);
    final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
    final form = ExpenseFormForm(
      useFormGroup(
        () => ExpenseFormForm.formElements(
          ExpenseForm(
            amount: switch ((expense, inbox?.amount ?? bank?.amount)) {
              (final saved?, _) => formatMoneyInput(saved.originalAmount ?? saved.amount),
              (null, final proposed?) => formatMoneyInput(proposed),
              _ => "",
            },
            title:
                expense?.title ??
                (bank != null
                    ? (bankIsShop ? "" : bank.counterparty ?? "")
                    : inbox?.kind == InboxKind.receipt
                    ? ""
                    : inbox?.title ?? ""),
            store:
                expense?.store ??
                store ??
                (bank != null
                    ? (bankIsShop ? bank.counterparty ?? "" : "")
                    : inbox?.kind == InboxKind.receipt
                    ? inbox?.title ?? ""
                    : ""),
            notes: expense?.notes ?? inbox?.subject ?? bank?.description ?? "",
          ),
        ),
      ),
      null,
      null,
    );
    final day = useState(switch ((expense, inbox?.issuedOn ?? bank?.bookedOn)) {
      (final saved?, _) => readDay(saved.spentOn),
      (null, final issued?) => readDay(issued),
      _ => today(),
    });
    final currency = useState(
      expense?.currency ??
          (inboxForeign
              ? inbox!.currency!
              : bankForeign
              ? bank.currency
              : CurrencyConfig.home),
    );
    final payer = useState<UuidValue?>(switch ((expense, bank)) {
      (final saved?, _) => saved.payerId,
      // The account's owner, or the joint account.
      (null, final payment?) => payment.payerId,
      _ => household?.defaultPayerId,
    });
    final split = useState(expense?.split ?? SplitKind.household);
    final customRatioA = useState(
      expense == null || expense.amount == 0
          ? household?.ratioA ?? HouseholdConfig.defaultRatioA
          : _roundToStep(expense.shareA * HouseholdConfig.ratioScale ~/ expense.amount),
    );
    final category = useState(expense?.category ?? inbox?.category ?? bank?.category ?? ExpenseCategory.groceries);
    final suggested = useState(false);
    final appliedScheme = useState<String?>(null);
    final lines = useState<List<ReceiptLine>>([for (final item in items) receiptLineOf(item)]);
    final pending = useState<List<PendingAttachment>>([]);
    final lineRules = useRef<String?>(null);
    final categoryTouched = useRef(
      expense != null || inbox?.category != null || (bank?.category != null && !bankIsShop),
    );
    final amountText = useStream(form.amountControl.valueChanges, initialData: form.amountControl.value).data ?? "";
    final storeText = useStream(form.storeControl.valueChanges, initialData: form.storeControl.value).data ?? "";
    final monthExpenses = ref.watch(monthExpensesProvider(monthKey(day.value))).value ?? const IListConst<Expense>([]);
    final writer = ref.watch(expensesWriterProvider.notifier);

    void applyHint(String value) {
      if (categoryTouched.value) return;
      if (schemeFor(value, schemes) case final scheme?) {
        split.value = scheme.split;
        if (scheme.customRatioA case final ratio?) customRatioA.value = ratio;
        if (scheme.category case final saved?) category.value = saved;
        lineRules.value = scheme.itemRules;
        appliedScheme.value = scheme.name;
        suggested.value = true;
        return;
      }
      appliedScheme.value = null;
      final hint = storeHint(value, history);
      if (hint == null) return;
      category.value = hint.category;
      split.value = hint.split;
      suggested.value = true;
    }

    useEffect(() {
      if (expense == null && storeText.isNotEmpty) applyHint(storeText);
      return null;
    }, [storeText, history.length, schemes.length]);

    final entered = parseMoney(amountText) ?? 0;
    final foreign = currency.value != CurrencyConfig.home;
    final rate = foreign ? ref.watch(exchangeRateProvider(currency.value, day.value)) : null;
    final amount = switch (rate) {
      null => entered,
      AsyncData(:final value) => convertToPln(entered, value.rate),
      _ => 0,
    };
    final householdRatioA = ratioFor(category.value, exceptions, household?.ratioA ?? HouseholdConfig.defaultRatioA);
    final ratio = split.value == SplitKind.custom ? customRatioA.value : householdRatioA;
    final payerSlot = household?.slotOf(payer.value);
    final byLines = split.value == SplitKind.items;
    final listed = lines.value.fold(0, (total, line) => total + line.amount);
    final shares = byLines
        ? splitLines(
            amount: amount,
            lines: lines.value.map((line) => (amount: line.amount, split: line.split)),
            ratioA: householdRatioA,
            payer: payerSlot,
          )
        : splitAmount(amount: amount, split: split.value, ratioA: ratio, payer: payerSlot);
    final storeName = storeText.trim().isEmpty ? null : storeText.trim();
    final duplicate = isDuplicate(
      store: storeName,
      spentOn: storeDay(day.value),
      amount: amount,
      id: expense?.id,
      expenses: monthExpenses,
    );

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      if (byLines && listed > amount) return;
      if (rate != null && !rate.hasValue) return;
      final model = form.model;
      final title = model.title.trim();
      final notes = model.notes.trim();
      final row =
          (expense ??
                  Expense(
                    title: "",
                    amount: 0,
                    currency: CurrencyConfig.home,
                    category: category.value,
                    spentOn: storeDay(day.value),
                    split: split.value,
                    shareA: 0,
                    shareB: 0,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: title.isNotEmpty ? title : storeName ?? expenseCategoryName(category.value),
                store: storeName,
                amount: amount,
                currency: currency.value,
                originalAmount: foreign ? entered : null,
                category: category.value,
                spentOn: storeDay(day.value),
                payerId: payer.value,
                split: split.value,
                shareA: shares.a,
                shareB: shares.b,
                notes: notes.isEmpty ? null : notes,
              );
      final saved = await writer.save(
        row,
        items: [
          if (byLines)
            for (final line in lines.value) _itemOf(line, ratioA: householdRatioA, payer: payerSlot),
        ],
      );
      final id = saved.id;
      if (id != null) {
        await ref
            .read(attachmentWriterProvider.notifier)
            .addPending(kind: AttachmentOwner.expense, ownerId: id, pending: pending.value);
        if (bank != null) await ref.read(bankTransactionActionsProvider.notifier).markSaved(bank, id);
        if (inbox != null) {
          final actions = ref.read(inboxActionsProvider.notifier);
          await actions.markSaved(inbox, kind: AttachmentOwner.expense, savedId: id);
          if (inbox.kind == InboxKind.invoice) {
            await actions.addPaymentDeadline(inbox, title: t.expenses.inbox.paymentTitle(name: saved.title));
          }
        }
      }
      onDone();
    }

    final saveOnce = useSingleRun(save);

    Future<void> saveScheme() async {
      final custom = split.value == SplitKind.custom ? customRatioA.value : null;
      final summary = schemeSummary(
        store: storeName,
        split: split.value,
        customRatioA: custom,
        category: category.value,
        household: household,
      );
      final name = await showAppSheet<String>(
        context,
        title: t.expenses.ratios.saveScheme,
        builder: (_) => SchemeNameSheet(initial: storeName ?? "", summary: summary),
      );
      if (name == null) return;
      final scheme = SplitScheme(
        name: name,
        store: storeName,
        split: split.value,
        customRatioA: custom,
        category: category.value,
        itemRules: byLines ? encodeRules(lines.value.map((line) => (name: line.name, split: line.split))) : null,
        createdAt: clock.now().toUtc(),
      );
      await writer.saveScheme(scheme);
      if (!context.mounted) return;
      showUndoSnackbar(context, message: t.expenses.ratios.schemeSaved(name: name));
    }

    final scanner = ref.watch(textScannerProvider);
    final review = useAiReview(ref);
    void applyReceipt(ScannedPhoto scan) {
      pending.value = [...pending.value, scan.file];
      final found = parseReceipt(scan.text);
      if (found.total case final total?) form.amountControl.value = formatMoneyInput(total);
      if (found.store case final name?) form.storeControl.value = name;
      if (found.day case final scanned?) day.value = scanned;
      final nothing = found.total == null && found.store == null && found.day == null;
      showUndoSnackbar(context, message: nothing ? t.expenses.scan.nothing : t.expenses.scan.check);
      final scannedDay = day.value;
      review.start((reviewer) async {
        final ai = await reviewReceipt(reviewer, scan, found);
        if (ai == null) return null;
        return [
          reviewField<int>(
            key: "total",
            label: t.expenses.edit.amountLabel,
            rules: found.total,
            ai: ai.total,
            show: formatMoney,
            put: (value) => form.amountControl.value = value == null ? "" : formatMoneyInput(value),
            current: () => parseMoney(form.amountControl.value ?? ""),
          ),
          reviewField<String>(
            key: "store",
            label: t.expenses.edit.storeLabel,
            rules: found.store,
            ai: ai.store,
            show: (value) => value,
            put: (value) => form.storeControl.value = value ?? "",
            current: () => filledText(form.storeControl.value),
            same: sameText,
            close: closeText,
          ),
          reviewField<DateTime>(
            key: "day",
            label: t.expenses.edit.dateLabel,
            rules: found.day,
            ai: ai.day,
            show: formatDay,
            put: (value) => day.value = value ?? scannedDay,
            current: () => found.day == null && sameDay(day.value, scannedDay) ? null : day.value,
            same: sameDay,
          ),
        ];
      });
    }

    Future<void> scanReceipt() async {
      final scan = await scanner.scan(ScanSource.camera);
      if (scan != null && context.mounted) applyReceipt(scan);
    }

    usePhotoOnOpen(ref, enabled: scanOnOpen, onPhoto: applyReceipt);

    void delete(Expense expense) {
      final deleted = writer.delete(expense);
      showUndoSnackbar(
        context,
        message: t.common.deleted(name: expense.title),
        onUndo: () => unawaited(deleted.then((removed) => writer.restore(expense, removed))),
      );
      onDone();
    }

    Future<void> openLine(int? index) async {
      final current = index == null ? null : lines.value[index];
      final result = await showAppSheet<LineSheetResult>(
        context,
        title: current == null ? t.expenses.lines.newTitle : current.name,
        builder: (_) => LineSheet(
          initial: current == null ? null : (name: current.name, amount: current.amount, discount: current.discount),
        ),
      );
      if (result == null) return;
      final next = [...lines.value];
      if (index != null && result.removed) {
        next.removeAt(index);
      } else if (!result.removed) {
        final line = (
          name: result.name,
          amount: result.price - result.discount,
          discount: result.discount,
          split: current?.split ?? ruleSplit(result.name, lineRules.value) ?? SplitKind.household,
        );
        if (index == null) {
          next.add(line);
        } else {
          next[index] = line;
        }
      }
      lines.value = next;
    }

    final stores = knownStores(history)
        .where((name) => name.toLowerCase() != storeText.trim().toLowerCase())
        .take(_storeSuggestions);
    final amountMessages = {AmountValidator.key: (_) => t.common.validation.amount};
    return AppScreen(
      title: expense == null ? t.expenses.edit.newTitle : t.expenses.edit.editTitle,
      leading: AppIconButton(icon: AppIcons.x, tooltip: t.common.cancel, onPressed: onDone),
      trailing: [
        if (expense == null && scanner.isSupported)
          AppIconButton(
            icon: AppIcons.camera,
            tooltip: t.expenses.scan.button,
            onPressed: () => unawaited(scanReceipt()),
          ),
      ],
      bottomPadding: AppSpacing.xl,
      slivers: [
        SliverToBoxAdapter(
          child: ReactiveForm(
            formGroup: form.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AiReviewCard(
                  running: review.running,
                  fields: review.fields,
                  usingAi: review.usingAi,
                  onPick: review.pick,
                ),
                ReactiveAppTextField<String>(
                  formControl: form.amountControl,
                  label: t.expenses.edit.amountLabel,
                  hint: t.expenses.edit.amountHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  validationMessages: amountMessages,
                ),
                const Gap(AppSpacing.sm),
                CurrencyField(
                  currency: currency.value,
                  rate: rate,
                  pln: amount,
                  onChanged: (value) => currency.value = value,
                ),
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.storeControl,
                  label: t.expenses.edit.storeLabel,
                  hint: t.expenses.edit.storeHint,
                  textInputAction: TextInputAction.next,
                ),
                if (stores.isNotEmpty) ...[
                  const Gap(AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final name in stores)
                        AppChip(
                          label: name,
                          icon: AppIcons.storefront,
                          selected: false,
                          onTap: () => form.storeControl.value = name,
                        ),
                    ],
                  ),
                ],
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.titleControl,
                  label: t.expenses.edit.titleLabel,
                  hint: t.expenses.edit.titleHint,
                  textInputAction: TextInputAction.next,
                ),
                const Gap(AppSpacing.md),
                Text(t.expenses.edit.dateLabel, style: context.typo.secondary),
                const Gap(AppSpacing.xs),
                Wrap(
                  children: [
                    AppChip(
                      label: formatDay(day.value),
                      icon: AppIcons.calendarBlank,
                      selected: true,
                      onTap: () => unawaited(
                        showAppDatePicker(context, initial: day.value).then((picked) {
                          if (picked != null) day.value = picked;
                        }),
                      ),
                    ),
                  ],
                ),
                if (duplicate) ...[
                  const Gap(AppSpacing.sm),
                  Text(
                    t.expenses.edit.duplicate(
                      store: storeName ?? "",
                      day: formatDay(day.value),
                      amount: formatMoney(amount),
                    ),
                    style: context.typo.secondary.copyWith(color: context.appColors.warning),
                  ),
                ],
                const Gap(AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PayerSplitFields(
                        household: household,
                        payer: payer.value,
                        split: split.value,
                        customRatioA: customRatioA.value,
                        householdRatioA: householdRatioA,
                        allowItems: true,
                        onPayer: (value) => payer.value = value,
                        onSplit: (value) => split.value = value,
                        onCustomRatioA: (value) => customRatioA.value = value,
                      ),
                      if (byLines) ...[
                        const Gap(AppSpacing.md),
                        ReceiptLines(
                          lines: lines.value,
                          amount: amount,
                          ratioA: householdRatioA,
                          nameA: household?.memberBySlot(MemberSlot.a)?.name ?? "A",
                          nameB: household?.memberBySlot(MemberSlot.b)?.name,
                          onAdd: () => unawaited(openLine(null)),
                          onEdit: (index) => unawaited(openLine(index)),
                          onSplit: (index, kind) => lines.value = [
                            for (final (i, line) in lines.value.indexed)
                              if (i == index)
                                (name: line.name, amount: line.amount, discount: line.discount, split: kind)
                              else
                                line,
                          ],
                        ),
                      ],
                      const Gap(AppSpacing.md),
                      Row(
                        children: [
                          Expanded(child: Text(t.expenses.edit.categoryLabel, style: context.typo.secondary)),
                          if (suggested.value && !categoryTouched.value)
                            Text(switch (appliedScheme.value) {
                              final name? => t.expenses.ratios.schemeApplied(name: name),
                              null => t.expenses.edit.suggested,
                            }, style: context.typo.caption),
                        ],
                      ),
                      const Gap(AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final value in ExpenseCategory.values)
                            AppChip(
                              label: expenseCategoryName(value),
                              icon: expenseCategoryIcon(value),
                              selected: category.value == value,
                              onTap: () {
                                categoryTouched.value = true;
                                category.value = value;
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppButton(
                  label: t.expenses.ratios.saveScheme,
                  icon: AppIcons.star,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () => unawaited(saveScheme()),
                ),
                const Gap(AppSpacing.sm),
                _Summary(household: household, payer: payer.value, shares: shares),
                const Gap(AppSpacing.md),
                RecordAttachments(
                  kind: AttachmentOwner.expense,
                  // The message's files show until save, which hands them over to the expense.
                  ownerId: expense?.id ?? inbox?.id,
                  pending: pending.value,
                  onAddPending: (file) => pending.value = [...pending.value, file],
                  onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
                ),
                const Gap(AppSpacing.md),
                ReactiveAppTextField<String>(
                  formControl: form.notesControl,
                  label: t.expenses.edit.notesLabel,
                  maxLines: 3,
                  minLines: 1,
                ),
                const Gap(AppSpacing.lg),
                AppButton(label: t.expenses.edit.save, expand: true, onPressed: () => unawaited(saveOnce())),
                if (expense != null) ...[
                  const Gap(AppSpacing.sm),
                  AppButton(
                    label: t.common.delete,
                    icon: AppIcons.trash,
                    variant: AppButtonVariant.text,
                    expand: true,
                    onPressed: () => delete(expense),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// What lands on each person and who pays back whom for this one expense.
class _Summary extends StatelessWidget {
  const _Summary({required this.household, required this.payer, required this.shares});

  final HouseholdState? household;
  final UuidValue? payer;
  final Shares shares;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final c = context.appColors;
    final a = household?.memberBySlot(MemberSlot.a);
    final b = household?.memberBySlot(MemberSlot.b);
    final style = context.typo.body.copyWith(color: c.onCobaltSoft);
    final payerSlot = household?.slotOf(payer);
    final String result;
    if (payer == null) {
      result = t.jointNote;
    } else {
      final (from, to, owed) = payerSlot == PersonSlot.a ? (b, a, shares.b) : (a, b, shares.a);
      result = owed == 0 || from == null || to == null
          ? t.noDebt
          : t.debt(from: from.name, to: to.name, amount: formatMoney(owed));
    }
    return AppCard(
      color: c.cobaltSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (a != null)
            Text(
              t.share(name: a.name, amount: formatMoney(shares.a)),
              style: style,
            ),
          if (b != null)
            Text(
              t.share(name: b.name, amount: formatMoney(shares.b)),
              style: style,
            ),
          const Gap(AppSpacing.sm),
          Text(result, style: context.typo.bodyStrong.copyWith(color: c.onCobaltSoft)),
        ],
      ),
    );
  }
}

int _roundToStep(int ratio) =>
    ((ratio / HouseholdConfig.ratioStep).round() * HouseholdConfig.ratioStep).clamp(0, HouseholdConfig.ratioScale);

/// A receipt line to save; the writer sets its expense and position.
ExpenseItem _itemOf(ReceiptLine line, {required int ratioA, required PersonSlot? payer}) {
  final shares = splitAmount(amount: line.amount, split: line.split, ratioA: ratioA, payer: payer);
  return ExpenseItem(
    expenseId: _unsaved,
    name: line.name,
    amount: line.amount,
    discount: line.discount,
    split: line.split,
    shareA: shares.a,
    shareB: shares.b,
    position: 0,
  );
}

final _unsaved = UuidValue.fromString("00000000-0000-0000-0000-000000000000");

const _storeSuggestions = 6;
