import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  const SavingsRequested();
}

class WithdrawalsRequested extends SavingsEvent {
  const WithdrawalsRequested();
}

// ---------- state ----------
class SavingsState extends Equatable {
  const SavingsState({
    this.status = ViewStatus.initial,
    this.ledger,
    this.message,
  });

  final ViewStatus status;
  final SavingsLedger? ledger; // preserved during pull-to-refresh / errors
  final String? message;

  /// [message] is intentionally not carried forward so stale errors clear.
  SavingsState copyWith({
    ViewStatus? status,
    SavingsLedger? ledger,
    String? message,
  }) =>
      SavingsState(
        status: status ?? this.status,
        ledger: ledger ?? this.ledger,
        message: message,
      );

  @override
  List<Object?> get props => [status, ledger, message];
}

// ---------- bloc ----------
class SavingsBloc extends Bloc<SavingsEvent, SavingsState> {
  SavingsBloc({
    required GetSavings getSavings,
    required GetWithdrawals getWithdrawals,
  })  : _getSavings = getSavings,
        _getWithdrawals = getWithdrawals,
        super(const SavingsState()) {
    on<SavingsRequested>(_onSavingsRequested);
    on<WithdrawalsRequested>(_onWithdrawalsRequested);
  }

  final GetSavings _getSavings;
  final GetWithdrawals _getWithdrawals;

  Future<void> _onSavingsRequested(
    SavingsRequested event,
    Emitter<SavingsState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getSavings();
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
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getWithdrawals();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (ledger) => emit(
        state.copyWith(status: ViewStatus.success, ledger: ledger),
      ),
    );
  }
}
