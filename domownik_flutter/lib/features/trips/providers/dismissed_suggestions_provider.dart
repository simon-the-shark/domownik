import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/trips_config.dart";

part "dismissed_suggestions_provider.g.dart";

/// Ids of the calendar events the person said are not trips; kept on this phone.
@Riverpod(keepAlive: true)
class DismissedSuggestions extends _$DismissedSuggestions {
  @override
  Future<ISet<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(TripsConfig.dismissedSuggestionsKey) ?? const <String>[]).toISet();
  }

  Future<void> dismiss(String eventId) => _change((ids) => ids.add(eventId));

  Future<void> restore(String eventId) => _change((ids) => ids.remove(eventId));

  Future<void> _change(ISet<String> Function(ISet<String> ids) change) async {
    final ids = change(await future);
    state = AsyncData(ids);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(TripsConfig.dismissedSuggestionsKey, ids.toList());
  }
}
