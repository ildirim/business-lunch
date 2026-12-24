import '../../../core/models/page.dart';
import '../../../core/network/api_client.dart';
import 'notification_models.dart';

/// In-app inbox (`/notifications/me`): announcements, branch status and menu changes, operational messages.
class NotificationRepository {
  NotificationRepository(this._api);
  final ApiClient _api;

  Future<PageResult<AppNotification>> list({bool unreadOnly = false, int page = 1}) => _api.get(
    '/notifications/me',
    query: {'unreadOnly': unreadOnly ? true : null, 'page': page, 'pageSize': 30},
    decode: (j) => PageResult.fromJson(asMap(j), AppNotification.fromJson),
  );

  Future<void> markRead(String id) => _api.patch('/notifications/$id/read', decode: (_) {});
}
