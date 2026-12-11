import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Items mirror Figma `Message (2).png`.
class NotificationsFakeDataSource implements NotificationsRemoteDataSource {
  NotificationsFakeDataSource({this.delay = const Duration(milliseconds: 400)});
  final Duration delay;

  @override
  Future<List<AppNotificationModel>> getNotifications() async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE NOTIFICATIONS matching Message (2).png.
    return const [
      AppNotificationModel(
        id: 'n-1',
        category: NotificationCategory.saving,
        title: 'Saving',
        body: 'Thanks for working with us.',
        dateLabel: 'Today',
        isRead: false,
      ),
      AppNotificationModel(
        id: 'n-2',
        category: NotificationCategory.finance,
        title: 'Finance',
        body: 'This month we will have a group meeting.',
        dateLabel: '12/10',
        isRead: false,
      ),
      AppNotificationModel(
        id: 'n-3',
        category: NotificationCategory.alert,
        title: 'Alert',
        body: 'Those who did not save last month will be contacted by admin.',
        dateLabel: '11/10',
        isRead: false,
      ),
      AppNotificationModel(
        id: 'n-4',
        category: NotificationCategory.account,
        title: 'Account',
        body: 'Some accounts have been locked. Please contact your admin.',
        dateLabel: '10/11',
        isRead: true,
      ),
      AppNotificationModel(
        id: 'n-5',
        category: NotificationCategory.withdraw,
        title: 'Withdraw',
        body: 'Withdrawals will be made with your member ID.',
        dateLabel: '10/12',
        isRead: true,
      ),
    ];
  }
}
