import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/domain/repositories/home_repository.dart';

class GetHomeAnalytics {
  GetHomeAnalytics(this._repository);
  final HomeRepository _repository;

  Future<Either<Failure, HomeAnalytics>> call() => _repository.getAnalytics();
}
