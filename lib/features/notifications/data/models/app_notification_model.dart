import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

/// JSON model for [AppNotification] (`GET /api/mobile/notifications/`).
class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.category,
    required super.title,
    required super.body,
    required super.dateLabel,
    super.isRead = false,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: JsonParsers.parseString(json['id']),
      category: parseCategory(JsonParsers.parseNullableString(json['category'])),
      title: JsonParsers.parseString(json['title']),
      body: JsonParsers.parseString(json['body']),
      dateLabel: JsonParsers.parseString(json['date_label']),
      isRead: JsonParsers.parseBool(json['is_read']),
    );
  }

  static NotificationCategory parseCategory(String? value) {
    return switch ((value ?? '').toLowerCase()) {
      'saving' || 'savings' => NotificationCategory.saving,
      'finance' => NotificationCategory.finance,
      'account' => NotificationCategory.account,
      'withdraw' || 'withdrawal' => NotificationCategory.withdraw,
      _ => NotificationCategory.alert,
    };
  }
}
