import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/repositories/home_repository.dart';

class GetDashboard {
  GetDashboard(this._repository);
  final HomeRepository _repository;

  Future<Either<Failure, DashboardSummary>> call() =>
      _repository.getDashboard();
}