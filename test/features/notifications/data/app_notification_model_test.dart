import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

void main() {
  test('AppNotificationModel.fromJson parses all categories and fields', () {
    final saving = AppNotificationModel.fromJson({
      'id': 1,
      'category': 'saving',
      'title': 'Saving',
      'body': 'Thanks for working with us.',
      'date_label': 'Today',
      'is_read': false,
    });
    final withdraw = AppNotificationModel.fromJson({
      'id': '2',
      'category': 'withdraw',
      'title': 'Withdraw',
      'body': 'Withdrawals require ID.',
      'date_label': '10/12',
      'is_read': true,
    });

    expect(saving.id, '1');
    expect(saving.category, NotificationCategory.saving);
    expect(saving.isRead, isFalse);

    expect(withdraw.category, NotificationCategory.withdraw);
    expect(withdraw.isRead, isTrue);
  });
}
