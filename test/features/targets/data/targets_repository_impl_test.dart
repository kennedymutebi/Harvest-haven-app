import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/data/repositories/targets_repository_impl.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockTargetsRemoteDataSource remote;
  late TargetsRepositoryImpl repo;

  const params = TargetDraftParams(
    name: 'School Fees',
    targetAmount: 5000,
    category: TargetCategory.education,
    isPriority: true,
  );

  const createdModel = SavingsTargetModel(
    id: 't-100',
    name: 'School Fees',
    savedAmount: 0,
    targetAmount: 5000,
    category: TargetCategory.education,
    isPriority: true,
  );

  const overviewModel = TargetsOverviewModel(
    unreadNotifications: 3,
    targets: [createdModel],
  );

  setUp(() {
    remote = MockTargetsRemoteDataSource();
    repo = TargetsRepositoryImpl(remote: remote);
  });

  test('getTargets returns overview on success', () async {
    when(() => remote.getTargets()).thenAnswer((_) async => overviewModel);

    final result = await repo.getTargets();

    expect(result, const Right<Failure, TargetsOverview>(overviewModel));
  });

  test('getTargets maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getTargets())
        .thenThrow(UnimplementedError('pending targets endpoint'));

    final result = await repo.getTargets();

    expect(
      result,
      const Left<Failure, TargetsOverview>(
        ServerFailure('pending targets endpoint'),
      ),
    );
  });

  test('createTarget returns created model on success', () async {
    when(() => remote.createTarget(params))
        .thenAnswer((_) async => createdModel);

    final result = await repo.createTarget(params);

    expect(result, const Right<Failure, SavingsTarget>(createdModel));
  });

  test('saveDraft maps NetworkException to NetworkFailure', () async {
    when(() => remote.saveDraft(params)).thenThrow(const NetworkException());

    final result = await repo.saveDraft(params);

    expect(result, const Left<Failure, SavingsTarget>(NetworkFailure()));
  });
}
