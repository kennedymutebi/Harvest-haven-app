import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_history.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_transactions.dart';

// ---------- events ----------
sealed class TransactionsEvent extends Equatable {
  const TransactionsEvent();
  @override
  List<Object?> get props => [];
}

class TransactionsRequested extends TransactionsEvent {
  const TransactionsRequested();
}

class HistoryRequested extends TransactionsEvent {
  const HistoryRequested(this.period);
  final HistoryPeriod period;

  @override
  List<Object?> get props => [period];
}

// ---------- state ----------
class TransactionsState extends Equatable {
  const TransactionsState({
    this.reportStatus = ViewStatus.initial,
    this.report,
    this.historyStatus = ViewStatus.initial,
    this.selectedPeriod = HistoryPeriod.monthly,
    this.history,
    this.message,
  });

  final ViewStatus reportStatus;
  final TransactionReport? report;
  final ViewStatus historyStatus;
  final HistoryPeriod selectedPeriod;
  final List<MonthSummary>? history;
  final String? message;

  /// [message] is not carried forward so stale errors clear automatically.
  TransactionsState copyWith({
    ViewStatus? reportStatus,
    TransactionReport? report,
    ViewStatus? historyStatus,
    HistoryPeriod? selectedPeriod,
    List<MonthSummary>? history,
    String? message,
  }) =>
      TransactionsState(
        reportStatus: reportStatus ?? this.reportStatus,
        report: report ?? this.report,
        historyStatus: historyStatus ?? this.historyStatus,
        selectedPeriod: selectedPeriod ?? this.selectedPeriod,
        history: history ?? this.history,
        message: message,
      );

  @override
  List<Object?> get props => [
        reportStatus,
        report,
        historyStatus,
        selectedPeriod,
        history,
        message,
      ];
}

// ---------- bloc ----------
class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc({
    required GetTransactions getTransactions,
    required GetHistory getHistory,
  })  : _getTransactions = getTransactions,
        _getHistory = getHistory,
        super(const TransactionsState()) {
    on<TransactionsRequested>(_onTransactionsRequested);
    on<HistoryRequested>(_onHistoryRequested);
  }

  final GetTransactions _getTransactions;
  final GetHistory _getHistory;

  Future<void> _onTransactionsRequested(
    TransactionsRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(state.copyWith(reportStatus: ViewStatus.loading));
    final result = await _getTransactions();
    result.fold(
      (failure) => emit(
        state.copyWith(
          reportStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (report) => emit(
        state.copyWith(reportStatus: ViewStatus.success, report: report),
      ),
    );
  }

  Future<void> _onHistoryRequested(
    HistoryRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(
      state.copyWith(
        historyStatus: ViewStatus.loading,
        selectedPeriod: event.period,
      ),
    );
    final result = await _getHistory(event.period);
    result.fold(
      (failure) => emit(
        state.copyWith(
          historyStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (history) => emit(
        state.copyWith(historyStatus: ViewStatus.success, history: history),
      ),
    );
  }
}
