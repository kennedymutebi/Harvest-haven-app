import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTransactions getTransactions;
  late MockGetHistory getHistory;

  const sampleReport = TransactionReport(
    unreadNotifications: 3,
    entries: [
      TransactionEntry(
        id: '1',
        type: TransactionType.withdrawal,
        title: 'Withdraw',
        subtitle: 'Successfully',
        amount: 3000280,
        dateGroup: 'Today',
      ),
    ],
  );

  const sampleHistory = [
    MonthSummary(
      id: 'oct-2026',
      periodLabel: 'October',
      asOfDate: '30/11/2026',
      totalCollected: 500000,
      totalWithdrawn: 20000,
      charges: 3000,
      closingBalance: 487000,
    ),
  ];

  setUp(() {
    getTransactions = MockGetTransactions();
    getHistory = MockGetHistory();
  });

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionsRequested emits [loading, success] with report',
    build: () {
      when(() => getTransactions())
          .thenAnswer((_) async => const Right(sampleReport));
      return TransactionsBloc(
        getTransactions: getTransactions,
        getHistory: getHistory,
      );
    },
    act: (b) => b.add(const TransactionsRequested()),
    expect: () => const [
      TransactionsState(reportStatus: ViewStatus.loading),
      TransactionsState(
        reportStatus: ViewStatus.success,
        report: sampleReport,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'HistoryRequested updates period and emits [loading, success]',
    build: () {
      when(() => getHistory(HistoryPeriod.daily))
          .thenAnswer((_) async => const Right(sampleHistory));
      return TransactionsBloc(
        getTransactions: getTransactions,
        getHistory: getHistory,
      );
    },
    act: (b) => b.add(const HistoryRequested(HistoryPeriod.daily)),
    expect: () => const [
      TransactionsState(
        historyStatus: ViewStatus.loading,
        selectedPeriod: HistoryPeriod.daily,
      ),
      TransactionsState(
        historyStatus: ViewStatus.success,
        selectedPeriod: HistoryPeriod.daily,
        history: sampleHistory,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'HistoryRequested emits failure while preserving cached history',
    build: () {
      when(() => getHistory(HistoryPeriod.annual))
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return TransactionsBloc(
        getTransactions: getTransactions,
        getHistory: getHistory,
      );
    },
    seed: () => const TransactionsState(
      historyStatus: ViewStatus.success,
      selectedPeriod: HistoryPeriod.monthly,
      history: sampleHistory,
    ),
    act: (b) => b.add(const HistoryRequested(HistoryPeriod.annual)),
    expect: () => const [
      TransactionsState(
        historyStatus: ViewStatus.loading,
        selectedPeriod: HistoryPeriod.annual,
        history: sampleHistory,
      ),
      TransactionsState(
        historyStatus: ViewStatus.failure,
        selectedPeriod: HistoryPeriod.annual,
        history: sampleHistory,
        message: 'No internet connection',
      ),
    ],
  );
}
