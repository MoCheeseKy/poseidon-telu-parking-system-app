import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/data/models/app_notification.dart';

class NotificationsPayload {
  final int unreadCount;
  final List<AppNotification> notifications;

  const NotificationsPayload({
    required this.unreadCount,
    required this.notifications,
  });
}

class NotificationRepository {
  final ApiClient _client;

  NotificationRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  Future<NotificationsPayload> getNotifications({bool onlyUnread = false}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: onlyUnread ? {'onlyUnread': 'true'} : null,
    );
    final body = response.data ?? <String, dynamic>{};
    final items = (body['notifications'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
    return NotificationsPayload(
      unreadCount: (body['unreadCount'] as num?)?.toInt() ?? 0,
      notifications: items,
    );
  }

  Future<void> markAsRead(String id) async {
    await _client.patch<Map<String, dynamic>>('/notifications/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _client.patch<Map<String, dynamic>>('/notifications/read-all');
  }
}
