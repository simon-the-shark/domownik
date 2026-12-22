import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/trips_repository.dart";
import "../widgets/line_sheet.dart";
import "packing.dart";

/// Changes to my packing list, with undo and the offer to remember a change for next time.
class PackingActions {
  PackingActions(this._context, WidgetRef ref, {required this._trip, required this._memberId})
    : _repository = ref.read(tripsRepositoryProvider.notifier);

  final BuildContext _context;

  /// Read at once: an undo can come after the screen is closed, when `ref` no longer works.
  final TripsRepository _repository;
  final Trip _trip;
  final UuidValue _memberId;

  /// Opens one line: how many, leaving it out, deleting. A change of a rule's line can become the rule.
  void openLine(PackingLine line) {
    final t = _context.t.trips;
    final rule = line.rule;
    final item = line.item;

    void learn(String message, String action, PackingRule Function() learned) {
      if (!_context.mounted) return;
      showUndoSnackbar(
        _context,
        message: message,
        actionLabel: action,
        onUndo: () async {
          await _repository.saveRule(learned(), before: rule?.rule);
          if (_context.mounted) showUndoSnackbar(_context, message: t.learn.learned);
        },
      );
    }

    unawaited(
      showAppSheet<void>(
        _context,
        title: line.name,
        builder: (_) => LineSheet(
          line: line,
          onQuantity: (quantity) async {
            await _repository.changeLine(_trip, _memberId, line, quantity: quantity);
            if (rule == null) return;
            learn(
              t.learn.quantity(name: line.name, n: quantity, computed: line.computed),
              t.learn.always,
              () => learnedQuantity(rule, line, quantity, _memberId, clock.now().toUtc()),
            );
          },
          onSkipped: (skipped) async {
            await _repository.changeLine(_trip, _memberId, line, skipped: skipped);
            if (!skipped || rule == null) return;
            learn(
              t.learn.skipped(name: line.name),
              t.learn.never,
              () => learnedSkip(rule, _memberId, clock.now().toUtc()),
            );
          },
          onReset: line.changed && item != null && line.reason is! ManualReason
              ? () => unawaited(_repository.resetQuantity(item))
              : null,
          onDelete: item != null && line.reason is ManualReason ? () => removeLine(line) : null,
        ),
      ),
    );
  }

  /// Swiped away: an item added by hand is deleted, any other line is left out. Both can be undone.
  Future<void> removeLine(PackingLine line) async {
    final item = line.item;
    if (item != null && line.reason is ManualReason) {
      await _repository.deleteItem(item);
      if (!_context.mounted) return;
      showUndoSnackbar(
        _context,
        message: _context.t.common.deleted(name: line.name),
        onUndo: () => unawaited(_repository.restoreItem(item)),
      );
      return;
    }
    await _repository.changeLine(_trip, _memberId, line, skipped: true);
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: _context.t.trips.learn.skipped(name: line.name),
      onUndo: () => unawaited(_repository.changeLine(_trip, _memberId, line, skipped: false)),
    );
  }

  /// Adds an item by hand to my list and offers to add it to every trip from now on.
  Future<void> addItem(String name) async {
    final t = _context.t.trips;
    await _repository.startList(_trip, _memberId);
    final item = await _repository.addItem(_trip, _memberId, name, PackingCategory.other, 1);
    if (!_context.mounted) return;
    showUndoSnackbar(
      _context,
      message: t.learn.added(name: name),
      actionLabel: t.learn.everyTrip,
      onUndo: () async {
        await _repository.saveRule(
          PackingRule(
            name: name,
            category: PackingCategory.other,
            amount: 1,
            memberId: _memberId,
            updatedAt: clock.now().toUtc(),
          ),
        );
        // The rule now puts it on this list too.
        await _repository.deleteItem(item);
        if (_context.mounted) showUndoSnackbar(_context, message: t.learn.learned);
      },
    );
  }
}
