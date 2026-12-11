import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<AppNotificationModel>> getNotifications();
}

/// Real API datasource placeholder for Notifications.
///
/// PENDING BACKEND ENDPOINT: Do not invent Django URLs. Once the backend
/// contract is confirmed, wrap `_dio.get(...)` with `apiCall` and parse items
/// via `AppNotificationModel.fromJson`.
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<List<AppNotificationModel>> getNotifications() {
    throw UnimplementedError(
      'Notifications API endpoint is not yet configured.',
    );
  }
}
