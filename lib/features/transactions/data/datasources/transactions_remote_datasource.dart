import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/month_summary_model.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/transaction_entry_model.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

abstract class TransactionsRemoteDataSource {
  Future<TransactionReportModel> getTransactions({DateTime? from, DateTime? to});
  Future<List<MonthSummaryModel>> getHistory(HistoryPeriod period);
}

/// Real Django REST API calls for Transaction Report & History under `/api/mobile`.
///
/// When [from] and [to] are omitted, the backend enforces the current
/// Africa/Kampala calendar month server-side.
class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  TransactionsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TransactionReportModel> getTransactions({
    DateTime? from,
    DateTime? to,
  }) =>
      apiCall(() async {
        final query = <String, dynamic>{};
        if (from != null) query['from'] = _isoDate(from);
        if (to != null) query['to'] = _isoDate(to);
        final res = await _dio.get<dynamic>(
          '/transactions/',
          queryParameters: query.isEmpty ? null : query,
        );
        return TransactionReportModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<List<MonthSummaryModel>> getHistory(HistoryPeriod period) =>
      apiCall(() async {
        final periodParam =
            period == HistoryPeriod.daily ? 'daily' : 'monthly';
        final res = await _dio.get<dynamic>(
          '/history/',
          queryParameters: {'period': periodParam},
        );
        final items =
            JsonParsers.extractMapList(res.data, const ['results', 'items']);
        final summaries = items
            .map(MonthSummaryModel.fromJson)
            .toList(growable: false);
        if (period == HistoryPeriod.annual) {
          return _aggregateAnnual(summaries);
        }
        return summaries;
      });

  List<MonthSummaryModel> _aggregateAnnual(List<MonthSummaryModel> monthly) {
    if (monthly.isEmpty) return const [];
    final byYear = <String, List<MonthSummaryModel>>{};
    for (final item in monthly) {
      final parsedDate = JsonParsers.parseNullableDateTime(item.asOfDate);
      final yearKey = parsedDate != null
          ? parsedDate.year.toString()
          : (RegExp(r'(20\d{2})').firstMatch(item.id)?.group(1) ??
              item.periodLabel);
      byYear.putIfAbsent(yearKey, () => <MonthSummaryModel>[]).add(item);
    }
    return byYear.entries.map((entry) {
      final list = entry.value;
      final collected = list.fold<int>(0, (s, e) => s + e.totalCollected);
      final withdrawn = list.fold<int>(0, (s, e) => s + e.totalWithdrawn);
      final charges = list.fold<int>(0, (s, e) => s + e.charges);
      final latest = list.first;
      return MonthSummaryModel(
        id: 'year-${entry.key}',
        periodLabel: entry.key,
        asOfDate: latest.asOfDate,
        totalCollected: collected,
        totalWithdrawn: withdrawn,
        charges: charges,
        closingBalance: latest.closingBalance,
        initiallyExpanded: true,
      );
    }).toList(growable: false);
  }
}
