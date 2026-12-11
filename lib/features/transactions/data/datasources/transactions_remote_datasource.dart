import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/month_summary_model.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/transaction_entry_model.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

abstract class TransactionsRemoteDataSource {
  Future<TransactionReportModel> getTransactions();
  Future<List<MonthSummaryModel>> getHistory(HistoryPeriod period);
}

/// Real API datasource placeholder for Transaction Report & History.
///
/// PENDING BACKEND ENDPOINTS: Do not invent Django URLs. Once backend
/// contracts are confirmed, wrap `_dio.get(...)` with `apiCall` and parse via
/// `TransactionReportModel.fromJson` / `MonthSummaryModel.fromJson`.
class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  TransactionsRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<TransactionReportModel> getTransactions() {
    throw UnimplementedError(
      'Transaction report API endpoint is not yet configured.',
    );
  }

  @override
  Future<List<MonthSummaryModel>> getHistory(HistoryPeriod period) {
    throw UnimplementedError(
      'Payment history API endpoint is not yet configured.',
    );
  }
}
