import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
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
  const TransactionsRequested({this.from, this.to});
  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

class HistoryRequested extends TransactionsEvent {
  const HistoryRequested(this.period);
  final HistoryPeriod period;

  @override
  List<Object?> get props => [period];
}

class _RealtimeTransactionsEventReceived extends TransactionsEvent {
  const _RealtimeTransactionsEventReceived(this.event);
  final RealtimeEvent event;

  @override
  List<Object?> get props => [event];
}

// ---------- state ----------
class TransactionsState extends Equatable {
  const TransactionsState({
    this.reportStatus = ViewStatus.initial,
    this.report,
    this.fromDate,
    this.toDate,
    this.historyStatus = ViewStatus.initial,
    this.selectedPeriod = HistoryPeriod.monthly,
    this.history,
    this.message,
  });

  final ViewStatus reportStatus;
  final TransactionReport? report;
  final DateTime? fromDate;
  final DateTime? toDate;
  final ViewStatus historyStatus;
  final HistoryPeriod selectedPeriod;
  final List<MonthSummary>? history;
  final String? message;

  /// [message] is not carried forward so stale errors clear automatically.
  TransactionsState copyWith({
    ViewStatus? reportStatus,
    TransactionReport? report,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDateRange = false,
    ViewStatus? historyStatus,
    HistoryPeriod? selectedPeriod,
    List<MonthSummary>? history,
    String? message,
  }) =>
      TransactionsState(
        reportStatus: reportStatus ?? this.reportStatus,
        report: report ?? this.report,
        fromDate: clearDateRange ? null : (fromDate ?? this.fromDate),
        toDate: clearDateRange ? null : (toDate ?? this.toDate),
        historyStatus: historyStatus ?? this.historyStatus,
        selectedPeriod: selectedPeriod ?? this.selectedPeriod,
        history: history ?? this.history,
        message: message,
      );

  @override
  List<Object?> get props => [
        reportStatus,
        report,
        fromDate,
        toDate,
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
    RealtimeService? realtimeService,
  })  : _getTransactions = getTransactions,
        _getHistory = getHistory,
        super(const TransactionsState()) {
    on<TransactionsRequested>(_onTransactionsRequested);
    on<HistoryRequested>(_onHistoryRequested);
    on<_RealtimeTransactionsEventReceived>(_onRealtimeEvent);
    _realtimeSub = realtimeService?.events.listen((ev) {
      if (!isClosed) {
        add(_RealtimeTransactionsEventReceived(ev));
      }
    });
  }

  final GetTransactions _getTransactions;
  final GetHistory _getHistory;
  StreamSubscription<RealtimeEvent>? _realtimeSub;

  Future<void> _onTransactionsRequested(
    TransactionsRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    final hasRange = event.from != null || event.to != null;
    emit(state.copyWith(
      reportStatus: ViewStatus.loading,
      fromDate: event.from,
      toDate: event.to,
      clearDateRange: !hasRange,
    ));
    final result = await _getTransactions(from: event.from, to: event.to);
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

  Future<void> _onRealtimeEvent(
    _RealtimeTransactionsEventReceived wrapper,
    Emitter<TransactionsState> emit,
  ) async {
    final event = wrapper.event;
    final currentReport = state.report;

    if (event.type == RealtimeEventType.notificationCreated &&
        currentReport != null) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : currentReport.unreadNotifications + 1;
      emit(
        state.copyWith(
          report: TransactionReport(
            entries: currentReport.entries,
            unreadNotifications: nextUnread,
          ),
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.notificationRead &&
        currentReport != null) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : (currentReport.unreadNotifications - 1).clamp(0, 1 << 30);
      emit(
        state.copyWith(
          report: TransactionReport(
            entries: currentReport.entries,
            unreadNotifications: nextUnread,
          ),
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.savingCreated ||
        event.type == RealtimeEventType.withdrawalCreated) {
      if (currentReport != null) {
        final rawId = JsonParsers.parseString(event.data['id']);
        final amount = JsonParsers.parseInt(event.data['amount']);
        final entryDate =
            JsonParsers.parseNullableDateTime(event.data['date']) ??
                DateTime.now();
        final isWithdrawal = event.type == RealtimeEventType.withdrawalCreated;
        final txId = isWithdrawal ? 'w_$rawId' : 's_$rawId';
        if (rawId.isNotEmpty &&
            _isDateInActiveRange(entryDate) &&
            !currentReport.entries.any((e) => e.id == txId || e.id == rawId)) {
          final incoming = TransactionEntry(
            id: txId,
            type: isWithdrawal
                ? TransactionType.withdrawal
                : TransactionType.deposit,
            title: isWithdrawal ? 'Withdraw' : 'Deposit',
            amount: amount,
            dateGroup: 'Today',
            date: entryDate,
            subtitle: 'Successfully',
          );
          emit(
            state.copyWith(
              reportStatus: ViewStatus.success,
              report: TransactionReport(
                entries: [incoming, ...currentReport.entries],
                unreadNotifications: currentReport.unreadNotifications,
              ),
            ),
          );
        }
      }
      if (state.history != null) {
        final res = await _getHistory(state.selectedPeriod);
        if (!isClosed) {
          res.fold(
            (_) {},
            (history) => emit(
              state.copyWith(historyStatus: ViewStatus.success, history: history),
            ),
          );
        }
      }
      return;
    }

    if (event.type == RealtimeEventType.savingUpdated ||
        event.type == RealtimeEventType.savingDeleted) {
      if (currentReport != null) {
        final res = await _getTransactions();
        if (!isClosed) {
          res.fold(
            (_) {},
            (report) => emit(
              state.copyWith(reportStatus: ViewStatus.success, report: report),
            ),
          );
        }
      }
      if (state.history != null) {
        final res = await _getHistory(state.selectedPeriod);
        if (!isClosed) {
          res.fold(
            (_) {},
            (history) => emit(
              state.copyWith(historyStatus: ViewStatus.success, history: history),
            ),
          );
        }
      }
    }
  }

  bool _isDateInActiveRange(DateTime entryDate) {
    final day = DateTime(entryDate.year, entryDate.month, entryDate.day);
    final from = state.fromDate;
    final to = state.toDate;
    if (from == null && to == null) {
      final now = DateTime.now();
      return day.year == now.year && day.month == now.month;
    }
    if (from != null &&
        day.isBefore(DateTime(from.year, from.month, from.day))) {
      return false;
    }
    if (to != null && day.isAfter(DateTime(to.year, to.month, to.day))) {
      return false;
    }
    return true;
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
