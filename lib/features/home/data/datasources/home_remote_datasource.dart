import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';
import 'package:harvest_haven_mobile/features/home/data/models/home_analytics_model.dart';

abstract class HomeRemoteDataSource {
  Future<DashboardSummaryModel> getDashboard();
  Future<HomeAnalyticsModel> getAnalytics();
}

/// Real Django REST API calls for Home (`GET /dashboard/` and `GET /analytics/`).
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<DashboardSummaryModel> getDashboard() => apiCall(() async {
        final res = await _dio.get<dynamic>('/dashboard/');
        return DashboardSummaryModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<HomeAnalyticsModel> getAnalytics() => apiCall(() async {
        final res = await _dio.get<dynamic>('/analytics/');
        return HomeAnalyticsModel.fromJson(JsonParsers.asMap(res.data));
      });
}
