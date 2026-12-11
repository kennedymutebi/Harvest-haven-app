import 'package:equatable/equatable.dart';

/// Notification categories shown in Figma `Message (2).png`.
enum NotificationCategory { saving, finance, alert, account, withdraw }

/// A member notification card shown on `NotificationsPage`.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.dateLabel,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final String dateLabel; // e.g. "Today", "12/10"
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        category: category,
        title: title,
        body: body,
        dateLabel: dateLabel,
        isRead: isRead ?? this.isRead,
      );

  @override
  List<Object?> get props => [id, category, title, body, dateLabel, isRead];
}
