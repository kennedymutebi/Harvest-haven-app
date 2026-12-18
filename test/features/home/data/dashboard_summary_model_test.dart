import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';

import '../../../helpers/fixtures.dart';

void main() {
  test('fromJson reads every field', () {
    final model = DashboardSummaryModel.fromJson({
      'display_name': 'Gega',
      'total_balance': 484010,
      'change_percent': 48.7,
      'withdrawals': 400000,
      'charges': 1490,
      'deposits': 560000,
      'last_month': 325500,
      'this_month': 560000,
      'target_name': 'school fee',
      'target_progress': 0.36,
      'received_today': 20000,
      'withdrawn_today': 20350,
      'unread_notifications': 3,
    });

    expect(model.props, sampleDashboard.props);
  });

  test('fromJson accepts whole numbers, numeric strings, and nulls safely', () {
    final model = DashboardSummaryModel.fromJson({
      'display_name': null,
      'total_balance': '1000.00',
      'change_percent': '50.25',
      'withdrawals': '250.00',
      'charges': null,
      'deposits': 1500.0,
      'last_month': '0',
      'this_month': '1500.00',
      'target_name': null,
      'target_progress': '0.75',
      'received_today': '200.00',
      'withdrawn_today': '0.00',
      'unread_notifications': '2',
    });

    expect(model.displayName, '');
    expect(model.totalBalance, 1000);
    expect(model.changePercent, 50.25);
    expect(model.withdrawals, 250);
    expect(model.charges, 0);
    expect(model.deposits, 1500);
    expect(model.targetName, '');
    expect(model.targetProgress, 0.75);
    expect(model.receivedToday, 200);
    expect(model.withdrawnToday, 0);
    expect(model.unreadNotifications, 2);
  });
}
