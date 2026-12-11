import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';
import 'package:harvest_haven_mobile/features/home/data/models/home_analytics_model.dart';

abstract class HomeRemoteDataSource {
  Future<DashboardSummaryModel> getDashboard();
  Future<HomeAnalyticsModel> getAnalytics();
}

/// Real API calls for Home.
///
/// - `GET /dashboard` is preserved as-is.
/// - `getAnalytics()` is an explicit placeholder until the Django REST API
///   exposes a confirmed analytics endpoint (do not invent a URL).
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<DashboardSummaryModel> getDashboard() => apiCall(() async {
        final res = await _dio.get<Map<String, dynamic>>('/dashboard');
        return DashboardSummaryModel.fromJson(res.data!);
      });

  @override
  Future<HomeAnalyticsModel> getAnalytics() {
    // PENDING BACKEND ENDPOINT: Replace with the confirmed Django REST API
    // analytics endpoint and parse via HomeAnalyticsModel.fromJson(res.data!).
    throw UnimplementedError(
      'Home analytics API endpoint is not yet configured.',
    );
  }
}
