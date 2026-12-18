import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/month_summary_model.dart';

void main() {
  test('MonthSummaryModel.fromJson reads every field accurately', () {
    final model = MonthSummaryModel.fromJson({
      'id': 'oct-2026',
      'period_label': 'October',
      'as_of_date': '30/11/2026',
      'total_collected': '500000.00',
      'total_withdrawn': '20000.00',
      'charges': '3000.00',
      'closing_balance': '487000.00',
      'initially_expanded': false,
    });

    expect(model.id, 'oct-2026');
    expect(model.periodLabel, 'October');
    expect(model.asOfDate, '30/11/2026');
    expect(model.totalCollected, 500000);
    expect(model.totalWithdrawn, 20000);
    expect(model.charges, 3000);
    expect(model.closingBalance, 487000);
    expect(model.initiallyExpanded, isFalse);
  });
}
