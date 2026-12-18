import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_savings.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_withdrawals.dart';

// ---------- events ----------
sealed class SavingsEvent extends Equatable {
  const SavingsEvent();
  @override
  List<Object?> get props => [];
}

class SavingsRequested extends SavingsEvent {
  const SavingsRequested({this.from, this.to});
  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

class WithdrawalsRequested extends SavingsEvent {
  const WithdrawalsRequested({this.from, this.to});
  final DateTime? from;
  final DateTime? to;

  @override
  List<Object?> get props => [from, to];
}

class _RealtimeSavingsEventReceived extends SavingsEvent {
  const _RealtimeSavingsEventReceived(this.event);
  final RealtimeEvent event;

  @override
  List<Object?> get props => [event];
}

// ---------- state ----------
class SavingsState extends Equatable {
  const SavingsState({
    this.status = ViewStatus.initial,
    this.ledger,
    this.fromDate,
    this.toDate,
    this.message,
  });

  final ViewStatus status;
  final SavingsLedger? ledger; // preserved during pull-to-refresh / errors
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? message;

  /// [message] is intentionally not carried forward so stale errors clear.
  SavingsState copyWith({
    ViewStatus? status,
    SavingsLedger? ledger,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDateRange = false,
    String? message,
  }) =>
      SavingsState(
        status: status ?? this.status,
        ledger: ledger ?? this.ledger,
        fromDate: clearDateRange ? null : (fromDate ?? this.fromDate),
        toDate: clearDateRange ? null : (toDate ?? this.toDate),
        message: message,
      );

  @override
  List<Object?> get props => [status, ledger, fromDate, toDate, message];
}

enum _LedgerMode { none, savings, withdrawals }

// ---------- bloc ----------
class SavingsBloc extends Bloc<SavingsEvent, SavingsState> {
  SavingsBloc({
    required GetSavings getSavings,
    required GetWithdrawals getWithdrawals,
    RealtimeService? realtimeService,
  })  : _getSavings = getSavings,
        _getWithdrawals = getWithdrawals,
        super(const SavingsState()) {
    on<SavingsRequested>(_onSavingsRequested);
    on<WithdrawalsRequested>(_onWithdrawalsRequested);
    on<_RealtimeSavingsEventReceived>(_onRealtimeEvent);
    _realtimeSub = realtimeService?.events.listen((ev) {
      if (!isClosed) {
        add(_RealtimeSavingsEventReceived(ev));
      }
    });
  }

  final GetSavings _getSavings;
  final GetWithdrawals _getWithdrawals;
  StreamSubscription<RealtimeEvent>? _realtimeSub;
  _LedgerMode _mode = _LedgerMode.none;

  Future<void> _onSavingsRequested(
    SavingsRequested event,
    Emitter<SavingsState> emit,
  ) async {
    _mode = _LedgerMode.savings;
    final hasRange = event.from != null || event.to != null;
    emit(state.copyWith(
      status: ViewStatus.loading,
      fromDate: event.from,
      toDate: event.to,
      clearDateRange: !hasRange,
    ));
    final result = await _getSavings(from: event.from, to: event.to);
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (ledger) => emit(
        state.copyWith(status: ViewStatus.success, ledger: ledger),
      ),
    );
  }

  Future<void> _onWithdrawalsRequested(
    WithdrawalsRequested event,
    Emitter<SavingsState> emit,
  ) async {
    _mode = _LedgerMode.withdrawals;
    final hasRange = event.from != null || event.to != null;
    emit(state.copyWith(
      status: ViewStatus.loading,
      fromDate: event.from,
      toDate: event.to,
      clearDateRange: !hasRange,
    ));
    final result = await _getWithdrawals(from: event.from, to: event.to);
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (ledger) => emit(
        state.copyWith(status: ViewStatus.success, ledger: ledger),
      ),
    );
  }

  void _onRealtimeEvent(
    _RealtimeSavingsEventReceived wrapper,
    Emitter<SavingsState> emit,
  ) {
    final current = state.ledger;
    if (current == null) return;
    final event = wrapper.event;

    if (event.type == RealtimeEventType.notificationCreated) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : current.unreadNotifications + 1;
      emit(
        state.copyWith(
          ledger: SavingsLedger(
            totalAmount: current.totalAmount,
            entries: current.entries,
            unreadNotifications: nextUnread,
          ),
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.notificationRead) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : (current.unreadNotifications - 1).clamp(0, 1 << 30);
      emit(
        state.copyWith(
          ledger: SavingsLedger(
            totalAmount: current.totalAmount,
            entries: current.entries,
            unreadNotifications: nextUnread,
          ),
        ),
      );
      return;
    }

    if (_mode == _LedgerMode.savings) {
      if (event.type == RealtimeEventType.savingCreated) {
        final entry = _parseEntry(event.data);
        if (entry == null ||
            !_isDateInActiveRange(entry.date) ||
            current.entries.any((e) => e.id == entry.id)) {
          return;
        }
        emit(
          state.copyWith(
            ledger: SavingsLedger(
              totalAmount: current.totalAmount + entry.amount,
              entries: [entry, ...current.entries],
              unreadNotifications: current.unreadNotifications,
            ),
          ),
        );
      } else if (event.type == RealtimeEventType.savingUpdated) {
        final entry = _parseEntry(event.data);
        if (entry == null) return;
        final idx = current.entries.indexWhere((e) => e.id == entry.id);
        if (idx == -1) return;
        final prev = current.entries[idx];
        final updated = List<SavingEntry>.from(current.entries)..[idx] = entry;
        emit(
          state.copyWith(
            ledger: SavingsLedger(
              totalAmount: current.totalAmount - prev.amount + entry.amount,
              entries: updated,
              unreadNotifications: current.unreadNotifications,
            ),
          ),
        );
      } else if (event.type == RealtimeEventType.savingDeleted) {
        final id = JsonParsers.parseString(event.data['id']);
        final idx = current.entries.indexWhere((e) => e.id == id);
        if (idx == -1) return;
        final prev = current.entries[idx];
        final updated = List<SavingEntry>.from(current.entries)..removeAt(idx);
        emit(
          state.copyWith(
            ledger: SavingsLedger(
              totalAmount: (current.totalAmount - prev.amount).clamp(0, 1 << 60),
              entries: updated,
              unreadNotifications: current.unreadNotifications,
            ),
          ),
        );
      }
    } else if (_mode == _LedgerMode.withdrawals &&
        event.type == RealtimeEventType.withdrawalCreated) {
      final entry = _parseEntry(event.data);
      if (entry == null ||
          !_isDateInActiveRange(entry.date) ||
          current.entries.any((e) => e.id == entry.id)) {
        return;
      }
      emit(
        state.copyWith(
          ledger: SavingsLedger(
            totalAmount: current.totalAmount + entry.amount,
            entries: [entry, ...current.entries],
            unreadNotifications: current.unreadNotifications,
          ),
        ),
      );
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
    if (from != null && day.isBefore(DateTime(from.year, from.month, from.day))) {
      return false;
    }
    if (to != null && day.isAfter(DateTime(to.year, to.month, to.day))) {
      return false;
    }
    return true;
  }

  SavingEntry? _parseEntry(Map<String, dynamic> data) {
    final id = JsonParsers.parseString(data['id']);
    if (id.isEmpty) return null;
    final amount = JsonParsers.parseInt(data['amount']);
    final date = JsonParsers.parseDateTime(
      data['date'],
      fallback: DateTime.now(),
    );
    return SavingEntry(id: id, date: date, amount: amount);
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
