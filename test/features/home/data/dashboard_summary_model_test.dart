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

  test('fromJson accepts whole numbers for decimal fields', () {
    final model = DashboardSummaryModel.fromJson({
      'display_name': 'Gega',
      'total_balance': 1000.0,
      'change_percent': 50,
      'withdrawals': 0,
      'charges': 0,
      'deposits': 0,
      'last_month': 0,
      'this_month': 0,
      'target_name': 'school fee',
      'target_progress': 1,
      'received_today': 0,
      'withdrawn_today': 0,
      'unread_notifications': 0,
    });

    expect(model.totalBalance, 1000);
    expect(model.changePercent, 50.0);
    expect(model.targetProgress, 1.0);
  });
}