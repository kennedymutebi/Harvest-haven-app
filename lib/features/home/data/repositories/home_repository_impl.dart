import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({required HomeRemoteDataSource remote}) : _remote = remote;

  final HomeRemoteDataSource _remote;

  @override
  Future<Either<Failure, DashboardSummary>> getDashboard() =>
      guardCall<DashboardSummary>(() => _remote.getDashboard());

  @override
  Future<Either<Failure, HomeAnalytics>> getAnalytics() async {
    try {
      return await guardCall<HomeAnalytics>(() => _remote.getAnalytics());
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Home analytics API endpoint is not yet configured.',
        ),
      );
    }
  }
}
