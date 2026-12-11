import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

/// JSON model for [AppNotification].
///
/// Expected item JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "id": "n-1",
///   "category": "saving",
///   "title": "Saving",
///   "body": "Thanks for working with us",
///   "date_label": "Today",
///   "is_read": false
/// }
/// ```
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
      id: json['id'].toString(),
      category: parseCategory(json['category'] as String?),
      title: json['title'] as String,
      body: json['body'] as String,
      dateLabel: (json['date_label'] as String?) ?? '',
      isRead: (json['is_read'] as bool?) ?? false,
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
