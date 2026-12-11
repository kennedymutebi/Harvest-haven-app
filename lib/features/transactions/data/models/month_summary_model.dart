import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

/// JSON model for [MonthSummary].
///
/// Expected item JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "id": "oct-2026",
///   "period_label": "October",
///   "as_of_date": "30/11/2026",
///   "total_collected": 500000,
///   "total_withdrawn": 20000,
///   "charges": 3000,
///   "closing_balance": 487000
/// }
/// ```
class MonthSummaryModel extends MonthSummary {
  const MonthSummaryModel({
    required super.id,
    required super.periodLabel,
    required super.totalCollected,
    required super.totalWithdrawn,
    required super.charges,
    required super.closingBalance,
    super.asOfDate,
    super.initiallyExpanded = true,
  });

  factory MonthSummaryModel.fromJson(Map<String, dynamic> json) {
    return MonthSummaryModel(
      id: json['id'].toString(),
      periodLabel: json['period_label'] as String,
      asOfDate: json['as_of_date'] as String?,
      totalCollected: (json['total_collected'] as num).toInt(),
      totalWithdrawn: (json['total_withdrawn'] as num).toInt(),
      charges: (json['charges'] as num).toInt(),
      closingBalance: (json['closing_balance'] as num).toInt(),
      initiallyExpanded: (json['initially_expanded'] as bool?) ?? true,
    );
  }
}
