import '../../../core/network/api_client.dart';
import 'notification_models.dart';

/// My in-app NotificationsPage (`/notifications/me`) and company news
/// (`/org/announcements/my`). Push (FCM) waits for APP-BE-08.
class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  /// Newest first.
  Future<List<FeedItem>> feed({bool unreadOnly = false, int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/notifications/me',
        query: {'size': size, if (unreadOnly) 'unreadOnly': true});
    return [
      for (final n in (page['content'] as List? ?? const []))
        FeedItem.fromJson(Map<String, dynamic>.from(n as Map)),
    ];
  }

  Future<int> unreadCount() async =>
      ((await _api.get<Map<String, dynamic>>('/notifications/me/unread-count'))['count'] as num?)
          ?.toInt() ??
      0;

  /// Idempotent.
  Future<void> markRead(String id) => _api.post<dynamic>('/notifications/me/$id/read');

  Future<void> markAllRead() => _api.post<dynamic>('/notifications/me/read-all');

  Future<List<Announcement>> announcements({int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/org/announcements/my', query: {'size': size});
    return [
      for (final a in (page['content'] as List? ?? const []))
        Announcement.fromJson(Map<String, dynamic>.from(a as Map)),
    ];
  }

  /// Full content; counts me as a viewer.
  Future<Announcement> announcement(String id) async =>
      Announcement.fromJson(await _api.get<Map<String, dynamic>>('/org/announcements/my/$id'));
}
