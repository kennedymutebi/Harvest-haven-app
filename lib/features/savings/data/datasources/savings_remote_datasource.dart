import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/savings/data/models/saving_entry_model.dart';

abstract class SavingsRemoteDataSource {
  Future<SavingsLedgerModel> getSavings();
  Future<SavingsLedgerModel> getWithdrawals();
}

/// Real API datasource placeholder for Savings & Withdrawals.
///
/// PENDING BACKEND ENDPOINTS: Do not invent Django URLs. Once the backend
/// contracts are confirmed, wrap `_dio.get(...)` with `apiCall` and parse via
/// `SavingsLedgerModel.fromJson(res.data!)`.
class SavingsRemoteDataSourceImpl implements SavingsRemoteDataSource {
  SavingsRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<SavingsLedgerModel> getSavings() {
    throw UnimplementedError(
      'Savings API endpoint is not yet configured.',
    );
  }

  @override
  Future<SavingsLedgerModel> getWithdrawals() {
    throw UnimplementedError(
      'Withdrawals API endpoint is not yet configured.',
    );
  }
}
