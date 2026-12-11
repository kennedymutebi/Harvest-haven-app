import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

abstract class TargetsRemoteDataSource {
  Future<TargetsOverviewModel> getTargets();
  Future<SavingsTargetModel> createTarget(TargetDraftParams params);
  Future<SavingsTargetModel> saveDraft(TargetDraftParams params);
}

/// Real API datasource placeholder for Savings Targets.
///
/// PENDING BACKEND ENDPOINTS: Do not invent Django URLs. Once backend
/// contracts are confirmed, wrap `_dio.get` / `_dio.post` with `apiCall` and
/// parse via `TargetsOverviewModel.fromJson` / `SavingsTargetModel.fromJson`.
class TargetsRemoteDataSourceImpl implements TargetsRemoteDataSource {
  TargetsRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<TargetsOverviewModel> getTargets() {
    throw UnimplementedError(
      'Savings targets list API endpoint is not yet configured.',
    );
  }

  @override
  Future<SavingsTargetModel> createTarget(TargetDraftParams params) {
    throw UnimplementedError(
      'Create savings target API endpoint is not yet configured.',
    );
  }

  @override
  Future<SavingsTargetModel> saveDraft(TargetDraftParams params) {
    throw UnimplementedError(
      'Save target draft API endpoint is not yet configured.',
    );
  }
}
