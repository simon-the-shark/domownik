import "package:clock/clock.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/reminder_config.dart";
import "../core/notifications.dart";
import "../utils/deadline_labels.dart";
import "../utils/reminders.dart";
import "active_deadlines_provider.dart";
import "auth_provider.dart";
import "deadline_categories_provider.dart";
import "household_provider.dart";
import "medicines_provider.dart";
import "settings_provider.dart";
import "shopping_list_keys_provider.dart";

part "reminders_provider.g.dart";

/// Keeps this phone's reminders in step with the local data: rescheduled whenever deadlines, medicines, the
/// household or the language change. Returns how many are scheduled. The app listens to it for its whole life. Signed
/// out, there are none: they name medicines and documents.
@riverpod
Future<int> reminders(Ref ref) async {
  if (ref.watch(authProvider.select((auth) => auth == null))) {
    await ref.read(appNotificationsProvider).cancelAll();
    return 0;
  }
  ref.watch(settingsProvider.select((settings) => settings.locale));
  final deadlines = await ref.watch(activeDeadlinesProvider.future);
  final medicines = await ref.watch(medicinesProvider.future);
  final household = await ref.watch(householdStateProvider.future);
  final categories = await ref.watch(deadlineCategoriesProvider.future);
  final shoppingItems = (await ref.watch(shoppingListKeysProvider.future)).length;
  final planned = plannedReminders(
    deadlines: deadlines,
    medicines: medicines,
    me: household.me?.id,
    now: clock.now(),
    deadlineDays: (deadline) =>
        deadlineCategoryOf(deadline, categories)?.daysBefore ?? ReminderConfig.deadlineDaysBefore,
    shoppingItems: shoppingItems,
  );
  await ref
      .read(appNotificationsProvider)
      .replaceAll(planned, openDeadlines: {for (final deadline in deadlines) ?deadline.id?.uuid});
  return planned.length;
}
