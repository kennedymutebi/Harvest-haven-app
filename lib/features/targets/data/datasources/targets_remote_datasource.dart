import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

abstract class TargetsRemoteDataSource {
  Future<TargetsOverviewModel> getTargets();
  Future<SavingsTargetModel> createTarget(TargetDraftParams params);
  Future<SavingsTargetModel> updateTarget(
    String targetId,
    TargetDraftParams params,
  );
  Future<void> deleteTarget(String targetId);
  Future<SavingsTargetModel> saveDraft(TargetDraftParams params);
}

/// Real Django REST API calls for Savings Targets under `/api/mobile`.
class TargetsRemoteDataSourceImpl implements TargetsRemoteDataSource {
  TargetsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TargetsOverviewModel> getTargets() => apiCall(() async {
        final res = await _dio.get<dynamic>('/targets/');
        return TargetsOverviewModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<SavingsTargetModel> createTarget(TargetDraftParams params) =>
      apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/targets/',
          data: _buildPayload(params, isDraft: false),
        );
        return SavingsTargetModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<SavingsTargetModel> updateTarget(
    String targetId,
    TargetDraftParams params,
  ) =>
      apiCall(() async {
        final res = await _dio.patch<dynamic>(
          '/targets/$targetId/',
          data: <String, dynamic>{
            'name': params.name,
            'target_amount': params.targetAmount,
            'category': SavingsTargetModel.categoryToApi(params.category),
            'target_date': _formatDate(params.targetDate),
            'is_priority': params.isPriority,
          },
        );
        return SavingsTargetModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<void> deleteTarget(String targetId) => apiCall(() async {
        await _dio.delete<dynamic>('/targets/$targetId/');
      });

  @override
  Future<SavingsTargetModel> saveDraft(TargetDraftParams params) =>
      apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/targets/',
          data: _buildPayload(params, isDraft: true),
        );
        return SavingsTargetModel.fromJson(JsonParsers.asMap(res.data));
      });

  static Map<String, dynamic> _buildPayload(
    TargetDraftParams params, {
    required bool isDraft,
  }) {
    return <String, dynamic>{
      'name': params.name,
      'target_amount': params.targetAmount,
      'category': SavingsTargetModel.categoryToApi(params.category),
      'target_date': _formatDate(params.targetDate),
      'is_priority': params.isPriority,
      'is_draft': isDraft,
    };
  }

  static String? _formatDate(DateTime? date) {
    if (date == null) return null;
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
