import '../../../core/network/api_client.dart';
import '../model/app_notification.dart';

/// 通知中心接口。
class NotificationRepository {
  NotificationRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<AppNotification>> fetchNotifications() async {
    final result = await _api.get<List<AppNotification>>(
      '/api/user/notifications',
      fromJson: (json) => (json as List)
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    return result.when(
      success: (data) => data,
      failure: (_, message) => throw Exception(message),
    );
  }
}
