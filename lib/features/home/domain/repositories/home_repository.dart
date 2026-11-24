import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';

abstract class HomeRepository {
  Future<Either<Failure, DashboardSummary>> getDashboard();
}