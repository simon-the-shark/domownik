import "dart:async";

import "package:domownik_client/domownik_client.dart" hide MedicineRepository;
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../providers/shopping_list_writer.dart";
import "../../../utils/dates.dart";
import "../../../utils/medicine_dates.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/medicine_repository.dart";
import "../models/imported_supply.dart";
import "../widgets/medicine_sheet.dart";
import "../widgets/purchase_history.dart";
import "../widgets/purchase_sheet.dart";
import "../widgets/review_sheet.dart";
import "diabetyk24_proposals.dart";
import "pack_code.dart";

/// What the cabinet's rows and buttons do: the sheets they open and the changes they save, each with undo.
class MedicineActions {
  MedicineActions(this._context, this._ref)
    : _repository = _ref.read(medicineRepositoryProvider.notifier),
      _shoppingList = _ref.read(shoppingListWriterProvider.notifier);

  final BuildContext _context;
  final WidgetRef _ref;

  // Read at once: an undo can come after the screen is closed, when `ref` no longer works.
  final MedicineRepository _repository;
  final ShoppingListWriter _shoppingList;

  Translations get _t => _context.t;

  IList<Medicine> get _medicines => _ref.read(medicinesProvider).value ?? const IListConst<Medicine>([]);

  List<Medicine> get _supplies => _medicines.where((item) => item.kind == MedicineKind.diabetes).toList();

  /// Opens [medicine], or a new one of [kind], filled from the [photo] of its box or the [code] on it.
  Future<void> open(Medicine? medicine, {required MedicineKind kind, PendingAttachment? photo, PackCode? code}) async {
    final household = await _ref.read(householdStateProvider.future);
    if (!_context.mounted) return;
    await showAppSheet<void>(
      _context,
      title: medicine != null
          ? _t.medicine.sheet.editTitle
          : kind == MedicineKind.diabetes
          ? _t.medicine.sheet.newSupply
          : _t.medicine.sheet.newMedicine,
      builder: (_) => MedicineSheet(
        medicine: medicine,
        photo: photo,
        code: code,
        kind: kind,
        household: household,
        onDeleted: (deleted, history) {
          if (!_context.mounted) return;
          showUndoSnackbar(
            _context,
            message: _t.common.deleted(name: deleted.name),
            onUndo: () => unawaited(_repository.restore(history)),
          );
        },
      ),
    );
  }

  /// Saves a purchase, with undo.
  Future<void> record(PurchaseInput input) async {
    final recorded = await _repository.recordPurchase(
      input.medicine,
      purchasedOn: input.purchasedOn,
      coverageDays: input.coverageDays,
      quantity: input.quantity,
      units: input.units,
      externalRef: input.externalRef,
    );
    if (recorded == null || !_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _t.medicine.purchase.saved(day: formatDay(readDay(recorded.after.nextPurchaseOn!))),
      onUndo: () => unawaited(_repository.undoPurchase(recorded)),
    );
  }

  /// One used: saved with undo.
  Future<void> use(Medicine medicine) async {
    final recorded = await _repository.recordUsage(medicine, day: today());
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _t.medicine.supplies.usedSaved(name: medicine.name),
      onUndo: () => unawaited(_repository.undoUsage(recorded)),
    );
  }

  /// A purchase typed by hand.
  void openPurchase() {
    final (all, supplies) = (_medicines, _supplies);
    final initial = nextMedicinePurchase(all) ?? supplies.firstOrNull;
    if (initial == null) return;
    unawaited(
      showAppSheet<void>(
        _context,
        title: _t.medicine.purchase.title,
        builder: (_) => PurchaseSheet(supplies: supplies, initial: initial, onSave: record),
      ),
    );
  }

  /// A purchase filled from a line of a Diabetyk24 order.
  void openImport(Diabetyk24Proposal proposal) => unawaited(
    showAppSheet<void>(
      _context,
      title: _t.medicine.purchase.title,
      builder: (_) => PurchaseSheet(
        supplies: _supplies,
        initial: proposal.medicine ?? _supplies.first,
        prefill: (
          purchasedOn: proposal.order.placedOn,
          units: proposal.item.units,
          coverageDays: proposal.coverageDays,
          externalRef: proposal.ref,
        ),
        onSave: record,
      ),
    ),
  );

  /// All the purchases the orders propose.
  Future<void> recordAll(List<({UuidValue medicineId, ImportedPurchase purchase})> lines) async {
    final recorded = await _repository.recordPurchases(lines);
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _t.medicine.diabetyk24.recordedAll(n: recorded.purchases.length),
      onUndo: () => unawaited(_repository.undoPurchases(recorded)),
    );
  }

  /// Supplies from the orders that the cabinet lacks.
  Future<void> addSupplies(List<SupplySetup> setups) async {
    final added = await _repository.addSupplies(setups);
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _t.medicine.diabetyk24.added(n: added.medicines.length),
      onUndo: () => unawaited(_repository.removeAddedSupplies(added)),
    );
  }

  /// Purchases and uses so far.
  void openHistory() => unawaited(
    showAppSheet<void>(
      _context,
      title: _t.medicine.history.title,
      builder: (_) => PurchaseHistory(
        onDeletePurchase: (purchase) => unawaited(_deletePurchase(purchase)),
        onDeleteUsage: (usage) => unawaited(_deleteUsage(usage)),
      ),
    ),
  );

  /// A purchase recorded by mistake.
  Future<void> _deletePurchase(MedicinePurchase purchase) async {
    final deleted = await _repository.deletePurchase(purchase);
    if (deleted == null || !_context.mounted) return;
    _showRemoved(
      await _repository.shown(deleted.after),
      onUndo: () => unawaited(_repository.undoDeletePurchase(deleted)),
    );
  }

  /// A use recorded by mistake.
  Future<void> _deleteUsage(MedicineUsage usage) async {
    final deleted = await _repository.deleteUsage(usage);
    if (deleted == null || !_context.mounted) return;
    _showRemoved(await _repository.shown(deleted.after), onUndo: () => unawaited(_repository.undoDeleteUsage(deleted)));
  }

  /// Says what is in stock now: it may have been corrected by hand after the mistake.
  void _showRemoved(Medicine medicine, {required VoidCallback onUndo}) => showUndoSnackbar(
    _context,
    message: switch (medicine.stock) {
      final stock? => _t.medicine.history.removedStock(name: medicine.name, n: stock),
      null => _t.medicine.history.removed(name: medicine.name),
    },
    onUndo: onUndo,
  );

  /// Puts the medicine on the shopping list.
  Future<void> runningOut(Medicine medicine) async {
    final added = await _shoppingList.add(
      [(name: medicine.name, quantity: null, unit: null, section: ShopSection.pharmacy)],
      source: ShoppingSource.medicine,
      sourceLabel: _t.medicine.title,
    );
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _t.medicine.medicines.addedToList(name: medicine.name),
      onUndo: () => unawaited(_shoppingList.remove(added)),
    );
  }

  Future<void> _discard(Medicine medicine) async {
    final history = await _repository.delete(medicine);
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _context.t.common.deleted(name: medicine.name),
      onUndo: () => unawaited(_repository.restore(history)),
    );
  }

  /// Going through the medicines that expire.
  void openReview() => unawaited(
    showAppSheet<void>(
      _context,
      title: _t.medicine.review.title,
      builder: (_) => ReviewSheet(
        onDiscard: (medicine) => unawaited(_discard(medicine)),
        onRunningOut: (medicine) => unawaited(runningOut(medicine)),
      ),
    ),
  );
}
