import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetSavings getSavings;
  late MockGetWithdrawals getWithdrawals;

  final savingsLedger = SavingsLedger(
    totalAmount: 3200000,
    unreadNotifications: 3,
    entries: [SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000)],
  );

  final withdrawalsLedger = SavingsLedger(
    totalAmount: 20350000,
    unreadNotifications: 3,
    entries: [SavingEntry(id: '1', date: DateTime(2026, 10, 5), amount: 500000)],
  );

  setUp(() {
    getSavings = MockGetSavings();
    getWithdrawals = MockGetWithdrawals();
  });

  blocTest<SavingsBloc, SavingsState>(
    'SavingsRequested emits [loading, success] with ledger',
    build: () {
      when(() => getSavings()).thenAnswer((_) async => Right(savingsLedger));
      return SavingsBloc(
        getSavings: getSavings,
        getWithdrawals: getWithdrawals,
      );
    },
    act: (b) => b.add(const SavingsRequested()),
    expect: () => [
      const SavingsState(status: ViewStatus.loading),
      SavingsState(status: ViewStatus.success, ledger: savingsLedger),
    ],
  );

  blocTest<SavingsBloc, SavingsState>(
    'WithdrawalsRequested emits [loading, success] with ledger',
    build: () {
      when(() => getWithdrawals())
          .thenAnswer((_) async => Right(withdrawalsLedger));
      return SavingsBloc(
        getSavings: getSavings,
        getWithdrawals: getWithdrawals,
      );
    },
    act: (b) => b.add(const WithdrawalsRequested()),
    expect: () => [
      const SavingsState(status: ViewStatus.loading),
      SavingsState(status: ViewStatus.success, ledger: withdrawalsLedger),
    ],
  );

  blocTest<SavingsBloc, SavingsState>(
    'failed refresh preserves cached ledger and emits failure message',
    build: () {
      when(() => getSavings())
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return SavingsBloc(
        getSavings: getSavings,
        getWithdrawals: getWithdrawals,
      );
    },
    seed: () => SavingsState(status: ViewStatus.success, ledger: savingsLedger),
    act: (b) => b.add(const SavingsRequested()),
    expect: () => [
      SavingsState(status: ViewStatus.loading, ledger: savingsLedger),
      SavingsState(
        status: ViewStatus.failure,
        ledger: savingsLedger,
        message: 'No internet connection',
      ),
    ],
  );
}
