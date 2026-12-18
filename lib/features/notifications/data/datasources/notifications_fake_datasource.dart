import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
class NotificationsFakeDataSource implements NotificationsRemoteDataSource {
  NotificationsFakeDataSource({this.delay = const Duration(milliseconds: 400)});
  final Duration delay;

  final List<AppNotificationModel> _items = [
    const AppNotificationModel(
      id: 'n-1',
      category: NotificationCategory.saving,
      title: 'Saving',
      body: 'Thanks for working with us.',
      dateLabel: 'Today',
      isRead: false,
    ),
    const AppNotificationModel(
      id: 'n-2',
      category: NotificationCategory.finance,
      title: 'Finance',
      body: 'This month we will have a group meeting.',
      dateLabel: '12/10',
      isRead: false,
    ),
    const AppNotificationModel(
      id: 'n-3',
      category: NotificationCategory.alert,
      title: 'Alert',
      body: 'Those who did not save last month will be contacted by admin.',
      dateLabel: '11/10',
      isRead: false,
    ),
    const AppNotificationModel(
      id: 'n-4',
      category: NotificationCategory.account,
      title: 'Account',
      body: 'Some accounts have been locked. Please contact your admin.',
      dateLabel: '10/11',
      isRead: true,
    ),
    const AppNotificationModel(
      id: 'n-5',
      category: NotificationCategory.withdraw,
      title: 'Withdraw',
      body: 'Withdrawals will be made with your member ID.',
      dateLabel: '10/12',
      isRead: true,
    ),
  ];

  @override
  Future<List<AppNotificationModel>> getNotifications() async {
    await Future<void>.delayed(delay);
    return List<AppNotificationModel>.unmodifiable(_items);
  }

  @override
  Future<int> getUnreadCount() async {
    return _items.where((n) => !n.isRead).length;
  }

  @override
  Future<AppNotificationModel> markAsRead(String notificationId) async {
    await Future<void>.delayed(delay);
    final idx = _items.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      final current = _items[idx];
      final updated = AppNotificationModel(
        id: current.id,
        category: current.category,
        title: current.title,
        body: current.body,
        dateLabel: current.dateLabel,
        isRead: true,
      );
      _items[idx] = updated;
      return updated;
    }
    return AppNotificationModel(
      id: notificationId,
      category: NotificationCategory.alert,
      title: 'Notification',
      body: '',
      dateLabel: 'Today',
      isRead: true,
    );
  }

  @override
  Future<void> markAllAsRead() async {
    await Future<void>.delayed(delay);
    for (var i = 0; i < _items.length; i++) {
      final current = _items[i];
      _items[i] = AppNotificationModel(
        id: current.id,
        category: current.category,
        title: current.title,
        body: current.body,
        dateLabel: current.dateLabel,
        isRead: true,
      );
    }
  }
}
