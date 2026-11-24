import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_dashboard.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = ViewStatus.initial,
    this.summary,
    this.message,
  });

  final ViewStatus status;
  final DashboardSummary? summary; // kept while refreshing or after an error
  final String? message;

  /// [message] is NOT carried over, so each new state clears it.
  HomeState copyWith({
    ViewStatus? status,
    DashboardSummary? summary,
    String? message,
  }) =>
      HomeState(
        status: status ?? this.status,
        summary: summary ?? this.summary,
        message: message,
      );

  @override
  List<Object?> get props => [status, summary, message];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required GetDashboard getDashboard})
      : _getDashboard = getDashboard,
        super(const HomeState());

  final GetDashboard _getDashboard;

  /// First load and pull-to-refresh both use this.
  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getDashboard();
    result.fold(
      (failure) => emit(
          state.copyWith(status: ViewStatus.failure, message: failure.message)),
      (summary) =>
          emit(state.copyWith(status: ViewStatus.success, summary: summary)),
    );
  }
}