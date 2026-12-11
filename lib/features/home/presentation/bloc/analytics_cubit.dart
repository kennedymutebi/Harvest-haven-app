import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_home_analytics.dart';

class AnalyticsState extends Equatable {
  const AnalyticsState({
    this.status = ViewStatus.initial,
    this.analytics,
    this.selectedMonth = '',
    this.monthDropdownOpen = false,
    this.message,
  });

  final ViewStatus status;
  final HomeAnalytics? analytics;
  final String selectedMonth;
  final bool monthDropdownOpen;
  final String? message;

  /// [message] is NOT carried over, so each new emission clears it.
  AnalyticsState copyWith({
    ViewStatus? status,
    HomeAnalytics? analytics,
    String? selectedMonth,
    bool? monthDropdownOpen,
    String? message,
  }) =>
      AnalyticsState(
        status: status ?? this.status,
        analytics: analytics ?? this.analytics,
        selectedMonth: selectedMonth ?? this.selectedMonth,
        monthDropdownOpen: monthDropdownOpen ?? this.monthDropdownOpen,
        message: message,
      );

  @override
  List<Object?> get props => [
        status,
        analytics,
        selectedMonth,
        monthDropdownOpen,
        message,
      ];
}

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({required GetHomeAnalytics getHomeAnalytics})
      : _getHomeAnalytics = getHomeAnalytics,
        super(const AnalyticsState());

  final GetHomeAnalytics _getHomeAnalytics;

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getHomeAnalytics();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (analytics) => emit(
        state.copyWith(
          status: ViewStatus.success,
          analytics: analytics,
          selectedMonth: state.selectedMonth.isEmpty
              ? analytics.selectedMonth
              : state.selectedMonth,
        ),
      ),
    );
  }

  void selectMonth(String month) {
    emit(state.copyWith(selectedMonth: month, monthDropdownOpen: false));
  }

  void toggleMonthDropdown() {
    emit(state.copyWith(monthDropdownOpen: !state.monthDropdownOpen));
  }
}
