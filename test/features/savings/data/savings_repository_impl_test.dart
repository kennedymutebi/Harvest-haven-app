import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/savings/data/models/saving_entry_model.dart';
import 'package:harvest_haven_mobile/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockSavingsRemoteDataSource remote;
  late SavingsRepositoryImpl repo;

  final ledgerModel = SavingsLedgerModel(
    totalAmount: 3200000,
    unreadNotifications: 3,
    entries: [
      SavingEntryModel(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
    ],
  );

  setUp(() {
    remote = MockSavingsRemoteDataSource();
    repo = SavingsRepositoryImpl(remote: remote);
  });

  test('getSavings returns ledger on success', () async {
    when(() => remote.getSavings()).thenAnswer((_) async => ledgerModel);

    final result = await repo.getSavings();

    expect(result, Right<Failure, SavingsLedger>(ledgerModel));
  });

  test('getSavings maps NetworkException to NetworkFailure', () async {
    when(() => remote.getSavings()).thenThrow(const NetworkException());

    final result = await repo.getSavings();

    expect(result, const Left<Failure, SavingsLedger>(NetworkFailure()));
  });

  test('getSavings maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getSavings())
        .thenThrow(UnimplementedError('pending savings endpoint'));

    final result = await repo.getSavings();

    expect(
      result,
      const Left<Failure, SavingsLedger>(
        ServerFailure('pending savings endpoint'),
      ),
    );
  });

  test('getWithdrawals returns ledger on success', () async {
    when(() => remote.getWithdrawals()).thenAnswer((_) async => ledgerModel);

    final result = await repo.getWithdrawals();

    expect(result, Right<Failure, SavingsLedger>(ledgerModel));
  });

  test('getWithdrawals maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getWithdrawals())
        .thenThrow(UnimplementedError('pending withdrawals endpoint'));

    final result = await repo.getWithdrawals();

    expect(
      result,
      const Left<Failure, SavingsLedger>(
        ServerFailure('pending withdrawals endpoint'),
      ),
    );
  });
}
