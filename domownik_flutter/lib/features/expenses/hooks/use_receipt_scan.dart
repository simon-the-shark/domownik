import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/currency_config.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "use_expense_form.dart";

/// Photographing the receipt: the photo is attached and the assistant fills in what the person hasn't changed since.
/// `scan` is null where there is no camera. With [onOpen] the form starts with the photo of the camera button.
({PhotoReader reader, VoidCallback? scan}) useReceiptScan(
  WidgetRef ref,
  ExpenseEditing editing, {
  required bool onOpen,
}) {
  final t = ref.context.t.expenses.edit;
  final camera = ref.watch(photoTakerProvider);
  final reader = usePhotoReading(ref);
  final (:form, :draft) = (form: editing.form, draft: editing.draft);

  void apply(PendingAttachment file) {
    editing.edit((draft) => draft.copyWith(pending: draft.pending.add(file)));
    bool put<T extends Object>(T? found, void Function(T value) fill) {
      if (found == null) return false;
      fill(found);
      return true;
    }

    reader.start<ReceiptReading>(
      read: (assistant) => assistant.receipt(file),
      fields: [
        (
          label: t.amountLabel,
          current: () => form.amountControl.value,
          fill: (receipt) => put(receipt.total, (total) => form.amountControl.value = formatMoneyInput(total)),
        ),
        (
          label: ref.context.t.expenses.currency.title,
          current: () => draft.value.currency,
          // Named only when it is another currency than the form had.
          fill: (receipt) =>
              receipt.total != null &&
              receipt.currency != draft.value.currency &&
              [CurrencyConfig.home, ...CurrencyConfig.foreign].contains(receipt.currency) &&
              put(receipt.currency, (code) => editing.edit((draft) => draft.copyWith(currency: code))),
        ),
        (
          label: t.storeLabel,
          current: () => form.storeControl.value,
          fill: (receipt) => put(receipt.store, (store) => form.storeControl.value = store),
        ),
        (
          label: t.dateLabel,
          current: () => draft.value.day,
          fill: (receipt) =>
              put(receipt.boughtOn, (bought) => editing.edit((draft) => draft.copyWith(day: readDay(bought)))),
        ),
        (
          label: t.categoryLabel,
          current: () => draft.value.category,
          // What this household usually picks for the store wins over a guess.
          fill: (receipt) =>
              !draft.value.categoryTouched &&
              !draft.value.suggested &&
              put(receipt.category, (guess) => editing.edit((draft) => draft.copyWith(category: guess))),
        ),
      ],
    );
  }

  Future<void> scan() async {
    final file = await camera.take();
    if (file != null && ref.context.mounted) apply(file);
  }

  usePhotoOnOpen(ref, enabled: onOpen, onPhoto: apply);
  return (reader: reader, scan: camera.isSupported ? () => unawaited(scan()) : null);
}
