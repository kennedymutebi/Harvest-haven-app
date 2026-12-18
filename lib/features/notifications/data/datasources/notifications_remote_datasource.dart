import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<AppNotificationModel>> getNotifications();
  Future<int> getUnreadCount();
  Future<AppNotificationModel> markAsRead(String notificationId);
  Future<void> markAllAsRead();
}

/// Real Django REST API calls for Notifications under `/api/mobile`.
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<AppNotificationModel>> getNotifications() => apiCall(() async {
        final res = await _dio.get<dynamic>('/notifications/');
        final items =
            JsonParsers.extractMapList(res.data, const ['results', 'items']);
        return items
            .map(AppNotificationModel.fromJson)
            .toList(growable: false);
      });

  @override
  Future<int> getUnreadCount() => apiCall(() async {
        final res = await _dio.get<dynamic>('/notifications/unread-count/');
        final map = JsonParsers.asMap(res.data);
        return JsonParsers.parseInt(map['unread_count']);
      });

  @override
  Future<AppNotificationModel> markAsRead(String notificationId) =>
      apiCall(() async {
        final res = await _dio.patch<dynamic>(
          '/notifications/$notificationId/read/',
        );
        return AppNotificationModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<void> markAllAsRead() => apiCall(() async {
        await _dio.post<dynamic>('/notifications/read-all/');
      });
}
