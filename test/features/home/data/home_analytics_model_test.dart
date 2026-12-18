import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/home/data/models/home_analytics_model.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';

void main() {
  test('fromJson reads summary fields and both chart series including string amounts',
      () {
    final model = HomeAnalyticsModel.fromJson({
      'total_saving_this_month': '5300000.00',
      'balance': '1000.00',
      'selected_month': 'Apr',
      'unread_notifications': '3',
      'balance_series': [
        {'month': 'Jan', 'low': '25.00', 'mid': 45, 'high': '65'},
        {'month': 'Apr', 'low': 22.5, 'mid': 45.0, 'high': 72.5},
      ],
      'monthly_savings': [
        {'month': 'JAN', 'amount': '370.00'},
        {'month': 'FEB', 'amount': 495.0},
      ],
    });

    expect(model.totalSavingThisMonth, 5300000);
    expect(model.balance, 1000);
    expect(model.selectedMonth, 'Apr');
    expect(model.unreadNotifications, 3);
    expect(
      model.balanceSeries,
      const [
        MonthlyBalancePoint(month: 'Jan', low: 25, mid: 45, high: 65),
        MonthlyBalancePoint(month: 'Apr', low: 22.5, mid: 45.0, high: 72.5),
      ],
    );
    expect(
      model.monthlySavings,
      const [
        MonthlySavingPoint(month: 'JAN', amount: 370),
        MonthlySavingPoint(month: 'FEB', amount: 495),
      ],
    );
  });

  test('fromJson defaults missing optional fields cleanly', () {
    final model = HomeAnalyticsModel.fromJson({
      'total_saving_this_month': 0,
      'balance': 0,
    });

    expect(model.selectedMonth, '');
    expect(model.unreadNotifications, 0);
    expect(model.balanceSeries, isEmpty);
    expect(model.monthlySavings, isEmpty);
  });
}
