import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

/// JSON model for [MonthSummary] (`GET /api/mobile/history/`).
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
      id: JsonParsers.parseString(json['id']),
      periodLabel: JsonParsers.parseString(json['period_label']),
      asOfDate:
          JsonParsers.parseNullableString(json['as_of_date'], emptyAsNull: true),
      totalCollected: JsonParsers.parseInt(json['total_collected']),
      totalWithdrawn: JsonParsers.parseInt(json['total_withdrawn']),
      charges: JsonParsers.parseInt(json['charges']),
      closingBalance: JsonParsers.parseInt(json['closing_balance']),
      initiallyExpanded: JsonParsers.parseBool(
        json['initially_expanded'],
        fallback: true,
      ),
    );
  }
}
