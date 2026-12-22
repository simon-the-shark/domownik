import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/apartment_config.dart";
import "../core/notifications.dart";
import "../i18n/strings.g.dart";
import "sync_session_provider.dart";

part "apartment_notice_alerts_provider.g.dart";

/// More new notices than this at once come as one summary instead of one notification each.
const _maxSingleAlerts = 3;

/// Tells this phone about news from the housing community (resolutions, announcements, meetings) that the server
/// brought from ToMojDom. Like the other notices it works while the app runs (no server push yet); what came while
/// it was closed is announced on the next start. Old announcements arriving with the first sync are not news.
/// Returns how many notices were announced last.
@Riverpod(keepAlive: true)
Stream<int> apartmentNoticeAlerts(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final notifications = ref.read(appNotificationsProvider);
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getInt(ApartmentConfig.noticesSeenKey);
  var seen = stored == null ? clock.now().toUtc() : DateTime.fromMillisecondsSinceEpoch(stored, isUtc: true);
  if (stored == null) await prefs.setInt(ApartmentConfig.noticesSeenKey, seen.millisecondsSinceEpoch);

  yield* ApartmentNotice.db.watch(session).asyncMap((notices) async {
    final now = clock.now().toUtc();
    final fresh = notices.where((notice) => notice.createdAt.isAfter(seen)).toList();
    if (fresh.isEmpty) return 0;
    seen = fresh.map((notice) => notice.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
    await prefs.setInt(ApartmentConfig.noticesSeenKey, seen.millisecondsSinceEpoch);
    final news = fresh.where((notice) => isNews(notice, now)).toList();
    // Read now, not when the stream starts: the language can change meanwhile.
    final a = t.apartment;
    if (news.length > _maxSingleAlerts) {
      await notifications.showNow(a.title, a.card.news(n: news.length));
      return news.length;
    }
    for (final notice in news) {
      final title = switch (notice.kind) {
        ApartmentNoticeKind.resolution => a.notification.resolution,
        ApartmentNoticeKind.announcement => a.notification.announcement,
        ApartmentNoticeKind.meeting => a.notification.meeting,
      };
      await notifications.showNow(title, notice.title);
    }
    return news.length;
  });
}

/// Whether [notice] is worth a notification: resolutions always, meetings still ahead, announcements from the last
/// [ApartmentConfig.newsDays] days.
bool isNews(ApartmentNotice notice, DateTime now) {
  final at = notice.at;
  return switch (notice.kind) {
    ApartmentNoticeKind.resolution => true,
    ApartmentNoticeKind.meeting => at == null || at.isAfter(now),
    ApartmentNoticeKind.announcement =>
      at == null || at.isAfter(now.subtract(const Duration(days: ApartmentConfig.newsDays))),
  };
}
