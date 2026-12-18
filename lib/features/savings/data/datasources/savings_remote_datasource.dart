import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/savings/data/models/saving_entry_model.dart';

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

abstract class SavingsRemoteDataSource {
  Future<SavingsLedgerModel> getSavings({DateTime? from, DateTime? to});
  Future<SavingsLedgerModel> getWithdrawals({DateTime? from, DateTime? to});
}

/// Real Django REST API calls for Savings & Withdrawals under `/api/mobile`.
///
/// When [from] and [to] are omitted, the backend enforces the current
/// Africa/Kampala calendar month server-side.
class SavingsRemoteDataSourceImpl implements SavingsRemoteDataSource {
  SavingsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  Map<String, dynamic>? _dateQuery(DateTime? from, DateTime? to) {
    final q = <String, dynamic>{};
    if (from != null) q['from'] = _isoDate(from);
    if (to != null) q['to'] = _isoDate(to);
    return q.isEmpty ? null : q;
  }

  @override
  Future<SavingsLedgerModel> getSavings({DateTime? from, DateTime? to}) =>
      apiCall(() async {
        final res = await _dio.get<dynamic>(
          '/savings/',
          queryParameters: _dateQuery(from, to),
        );
        return SavingsLedgerModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<SavingsLedgerModel> getWithdrawals({DateTime? from, DateTime? to}) =>
      apiCall(() async {
        final res = await _dio.get<dynamic>(
          '/withdrawals/',
          queryParameters: _dateQuery(from, to),
        );
        return SavingsLedgerModel.fromJson(JsonParsers.asMap(res.data));
      });
}
