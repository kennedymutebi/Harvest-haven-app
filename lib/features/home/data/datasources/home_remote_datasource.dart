import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';

abstract class HomeRemoteDataSource {
  Future<DashboardSummaryModel> getDashboard();
}

/// Real API call. Endpoint is ASSUMED until the API exists.
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<DashboardSummaryModel> getDashboard() => apiCall(() async {
        final res = await _dio.get<Map<String, dynamic>>('/dashboard');
        return DashboardSummaryModel.fromJson(res.data!);
      });
}