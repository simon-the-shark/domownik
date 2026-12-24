import "dart:typed_data";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/medicine_stock.dart";
import "../../../utils/personal_expense.dart";
import "../utils/data_archive.dart";

part "data_exporter.g.dart";

/// Everything of the household as one zip: every synced table as JSON and every attached photo and PDF (downloaded
/// first when only the other phone has it). The other person's personal expenses stay out, as on screen.
@Riverpod(keepAlive: true)
class DataExporter extends _$DataExporter {
  @override
  void build() {}

  Future<Uint8List> export({required void Function(int done, int total) onFile}) async {
    final session = await ref.read(syncSessionProvider.future);
    final household = await ref.read(householdStateProvider.future);
    final allExpenses = await Expense.db.find(session);
    final expenses = [
      for (final expense in allExpenses)
        if (!isPartnerPersonal(expense, household)) expense,
    ];
    final hidden = {
      for (final expense in allExpenses)
        if (isPartnerPersonal(expense, household)) expense.id,
    };
    final items = (await ExpenseItem.db.find(session)).where((item) => !hidden.contains(item.expenseId)).toList();
    final attachments = (await Attachment.db.find(session)).where((a) => !hidden.contains(a.ownerId)).toList();

    List<Map<String, Object?>> rows(Iterable<SerializableModel> models) => [
      for (final m in models) m.toJson() as Map<String, Object?>,
    ];
    final tables = <String, List<Map<String, Object?>>>{
      "household": rows(await Household.db.find(session)),
      "members": rows(await Member.db.find(session)),
      "recipes": rows(await Recipe.db.find(session)),
      "ingredients": rows(await Ingredient.db.find(session)),
      "recipe_steps": rows(await RecipeStep.db.find(session)),
      "cook_logs": rows(await CookLog.db.find(session)),
      "shopping_items": rows(await ShoppingItem.db.find(session)),
      "stores": rows(await Store.db.find(session)),
      "medicines": rows(await withCurrentStock(session, await Medicine.db.find(session))),
      "medicine_purchases": rows(await MedicinePurchase.db.find(session)),
      "medicine_usages": rows(await MedicineUsage.db.find(session)),
      "calendar_events": rows(await CalendarEvent.db.find(session)),
      "tasks": rows(await Task.db.find(session)),
      "task_suggestions": rows(await TaskSuggestion.db.find(session)),
      "deadlines": rows(await Deadline.db.find(session)),
      "deadline_reminders": rows(await DeadlineReminder.db.find(session)),
      "deadline_categories": rows(await DeadlineCategory.db.find(session)),
      "trips": rows(await Trip.db.find(session)),
      "trip_lists": rows(await TripList.db.find(session)),
      "trip_items": rows(await TripItem.db.find(session)),
      "notes": rows(await Note.db.find(session)),
      "note_items": rows(await NoteItem.db.find(session)),
      "packing_rules": rows(await PackingRule.db.find(session)),
      "expenses": rows(expenses),
      "expense_items": rows(items),
      "recurring_charges": rows(await RecurringCharge.db.find(session)),
      "split_schemes": rows(await SplitScheme.db.find(session)),
      "household_ratios": rows(await HouseholdRatio.db.find(session)),
      "category_ratios": rows(await CategoryRatio.db.find(session)),
      "settlements": rows(await Settlement.db.find(session)),
      "settlement_approvals": rows(await SettlementApproval.db.find(session)),
      "inbox": rows(await InboxDocument.db.find(session)),
      "apartment_balances": rows(await ApartmentBalance.db.find(session)),
      "apartment_entries": rows(await ApartmentEntry.db.find(session)),
      "apartment_notices": rows(await ApartmentNotice.db.find(session)),
      "attachments": rows(attachments),
    };

    final writer = ref.read(attachmentWriterProvider.notifier);
    final files = <ExportFile>[];
    final missing = <String>[];
    for (final (index, attachment) in attachments.indexed) {
      onFile(index, attachments.length);
      final bytes = await writer.load(attachment);
      if (bytes == null) {
        missing.add(attachment.storagePath);
      } else {
        files.add((path: attachment.storagePath, bytes: bytes));
      }
    }
    onFile(attachments.length, attachments.length);
    return buildDataArchive(
      tables: tables,
      files: files,
      missingFiles: missing,
      readme: t.settings.export.readme,
      exportedAt: clock.now(),
    );
  }
}
