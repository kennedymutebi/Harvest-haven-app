import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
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
  HomeCubit({
    required GetDashboard getDashboard,
    RealtimeService? realtimeService,
  })  : _getDashboard = getDashboard,
        super(const HomeState()) {
    _realtimeSub = realtimeService?.events.listen(_handleRealtimeEvent);
  }

  final GetDashboard _getDashboard;
  StreamSubscription<RealtimeEvent>? _realtimeSub;
  int _syncVersion = 0;
  String? _lastLocallyDeletedTargetId;

  /// First load and pull-to-refresh both use this.
  Future<void> load() async {
    final version = ++_syncVersion;
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getDashboard();
    if (isClosed || version != _syncVersion) return;
    result.fold(
      (failure) => emit(
          state.copyWith(status: ViewStatus.failure, message: failure.message)),
      (summary) =>
          emit(state.copyWith(status: ViewStatus.success, summary: summary)),
    );
  }

  /// Silent background reconciliation that updates summary fields without
  /// flashing a loading spinner or resetting scroll state.
  ///
  /// Ignores stale responses if a newer refresh or realtime event occurred
  /// while the request was in flight.
  Future<void> _silentRefresh() async {
    final version = ++_syncVersion;
    final result = await _getDashboard();
    if (isClosed || version != _syncVersion) return;
    result.fold(
      (_) {},
      (summary) =>
          emit(state.copyWith(status: ViewStatus.success, summary: summary)),
    );
  }

  void _handleRealtimeEvent(RealtimeEvent event) {
    if (isClosed) return;
    final current = state.summary;
    if (current == null) return;

    switch (event.type) {
      case RealtimeEventType.savingCreated:
      case RealtimeEventType.savingUpdated:
      case RealtimeEventType.savingDeleted:
        final balanceMap = event.data['balance'];
        final deltaAmount = JsonParsers.parseInt(event.data['amount']);
        var updated = current;
        var hasCompleteSnapshot = false;
        if (balanceMap is Map) {
          final map = Map<String, dynamic>.from(balanceMap);
          hasCompleteSnapshot =
              map.containsKey('received_today') && map.containsKey('deposits');
          updated = updated.copyWith(
            totalBalance: JsonParsers.parseInt(
                map['total_balance'], fallback: current.totalBalance),
            thisMonth: JsonParsers.parseInt(
                map['this_month'], fallback: current.thisMonth),
            lastMonth: JsonParsers.parseInt(
                map['brought_forward'], fallback: current.lastMonth),
            deposits: map.containsKey('deposits')
                ? JsonParsers.parseInt(map['deposits'], fallback: current.deposits)
                : current.deposits,
            withdrawals: map.containsKey('withdrawals')
                ? JsonParsers.parseInt(
                    map['withdrawals'], fallback: current.withdrawals)
                : current.withdrawals,
            receivedToday: map.containsKey('received_today')
                ? JsonParsers.parseInt(
                    map['received_today'], fallback: current.receivedToday)
                : current.receivedToday,
            withdrawnToday: map.containsKey('withdrawn_today')
                ? JsonParsers.parseInt(
                    map['withdrawn_today'], fallback: current.withdrawnToday)
                : current.withdrawnToday,
          );
        } else if (event.type == RealtimeEventType.savingCreated &&
            deltaAmount > 0) {
          updated = updated.copyWith(
            totalBalance: current.totalBalance + deltaAmount,
            thisMonth: current.thisMonth + deltaAmount,
            deposits: current.deposits + deltaAmount,
            receivedToday: _isEventDateToday(event.data['date'])
                ? current.receivedToday + deltaAmount
                : current.receivedToday,
          );
        }
        if (event.type == RealtimeEventType.savingCreated &&
            balanceMap is Map &&
            !hasCompleteSnapshot &&
            deltaAmount > 0) {
          updated = updated.copyWith(
            deposits: current.deposits + deltaAmount,
            receivedToday: _isEventDateToday(event.data['date'])
                ? current.receivedToday + deltaAmount
                : current.receivedToday,
          );
        }
        _syncVersion++;
        emit(state.copyWith(status: ViewStatus.success, summary: updated));
        if (!hasCompleteSnapshot) {
          unawaited(_silentRefresh());
        }
        return;

      case RealtimeEventType.withdrawalCreated:
        final balanceMap = event.data['balance'];
        final deltaAmount = JsonParsers.parseInt(event.data['amount']);
        var updated = current;
        var hasCompleteSnapshot = false;
        if (balanceMap is Map) {
          final map = Map<String, dynamic>.from(balanceMap);
          hasCompleteSnapshot = map.containsKey('withdrawn_today') &&
              map.containsKey('withdrawals');
          updated = updated.copyWith(
            totalBalance: JsonParsers.parseInt(
                map['total_balance'], fallback: current.totalBalance),
            thisMonth: JsonParsers.parseInt(
                map['this_month'], fallback: current.thisMonth),
            lastMonth: JsonParsers.parseInt(
                map['brought_forward'], fallback: current.lastMonth),
            deposits: map.containsKey('deposits')
                ? JsonParsers.parseInt(map['deposits'], fallback: current.deposits)
                : current.deposits,
            withdrawals: map.containsKey('withdrawals')
                ? JsonParsers.parseInt(
                    map['withdrawals'], fallback: current.withdrawals)
                : current.withdrawals,
            receivedToday: map.containsKey('received_today')
                ? JsonParsers.parseInt(
                    map['received_today'], fallback: current.receivedToday)
                : current.receivedToday,
            withdrawnToday: map.containsKey('withdrawn_today')
                ? JsonParsers.parseInt(
                    map['withdrawn_today'], fallback: current.withdrawnToday)
                : current.withdrawnToday,
          );
        } else if (deltaAmount > 0) {
          updated = updated.copyWith(
            totalBalance: (current.totalBalance - deltaAmount).clamp(0, 1 << 60),
          );
        }
        if (!hasCompleteSnapshot && deltaAmount > 0) {
          updated = updated.copyWith(
            withdrawals: current.withdrawals + deltaAmount,
            withdrawnToday: _isEventDateToday(event.data['date'])
                ? current.withdrawnToday + deltaAmount
                : current.withdrawnToday,
          );
        }
        _syncVersion++;
        emit(state.copyWith(status: ViewStatus.success, summary: updated));
        if (!hasCompleteSnapshot) {
          unawaited(_silentRefresh());
        }
        return;

      case RealtimeEventType.notificationCreated:
        final explicitCount = event.data['unread_count'];
        final nextCount = explicitCount is int
            ? explicitCount
            : current.unreadNotifications + 1;
        emit(
          state.copyWith(
            summary: current.copyWith(unreadNotifications: nextCount),
          ),
        );
        return;

      case RealtimeEventType.notificationRead:
        final explicitCount = event.data['unread_count'];
        final nextCount = explicitCount is int
            ? explicitCount
            : (current.unreadNotifications - 1).clamp(0, 1 << 30);
        emit(
          state.copyWith(
            summary: current.copyWith(unreadNotifications: nextCount),
          ),
        );
        return;

      case RealtimeEventType.targetCreated:
      case RealtimeEventType.targetUpdated:
      case RealtimeEventType.targetContributed:
        if (event.data.containsKey('next_target_name')) {
          final nextName =
              JsonParsers.parseString(event.data['next_target_name']).trim();
          final nextProgress = nextName.isEmpty
              ? 0.0
              : JsonParsers.parseDouble(event.data['next_target_progress'])
                  .clamp(0.0, 1.0);
          _syncVersion++;
          emit(
            state.copyWith(
              status: ViewStatus.success,
              summary: current.copyWith(
                targetName: nextName,
                targetProgress: nextProgress,
              ),
            ),
          );
          unawaited(_silentRefresh());
          return;
        }
        final rawTarget = event.data['target'] is Map
            ? Map<String, dynamic>.from(event.data['target'] as Map)
            : event.data;
        final isDraft = JsonParsers.parseBool(rawTarget['is_draft']);
        if (isDraft) return;
        final isPriority = JsonParsers.parseBool(rawTarget['is_priority']);
        final name = rawTarget['name']?.toString();
        final progress =
            JsonParsers.parseDouble(rawTarget['progress'], fallback: -1);
        if (name != null &&
            name.isNotEmpty &&
            (isPriority ||
                current.targetName.isEmpty ||
                current.targetName == name)) {
          _syncVersion++;
          emit(
            state.copyWith(
              status: ViewStatus.success,
              summary: current.copyWith(
                targetName: name,
                targetProgress: progress >= 0
                    ? progress.clamp(0.0, 1.0)
                    : current.targetProgress,
              ),
            ),
          );
        }
        unawaited(_silentRefresh());
        return;

      case RealtimeEventType.targetDeleted:
        final deletedId = JsonParsers.parseString(event.data['id']);
        if (event.data.containsKey('next_target_name')) {
          final nextName =
              JsonParsers.parseString(event.data['next_target_name']).trim();
          final nextProgress = nextName.isEmpty
              ? 0.0
              : JsonParsers.parseDouble(event.data['next_target_progress'])
                  .clamp(0.0, 1.0);
          if (deletedId.isNotEmpty) {
            _lastLocallyDeletedTargetId = deletedId;
          }
          _syncVersion++;
          emit(
            state.copyWith(
              status: ViewStatus.success,
              summary: current.copyWith(
                targetName: nextName,
                targetProgress: nextProgress,
              ),
            ),
          );
          unawaited(_silentRefresh());
          return;
        }
        if (deletedId.isNotEmpty &&
            deletedId == _lastLocallyDeletedTargetId) {
          _lastLocallyDeletedTargetId = null;
          unawaited(_silentRefresh());
          return;
        }
        _syncVersion++;
        emit(
          state.copyWith(
            status: ViewStatus.success,
            summary: current.copyWith(
              targetName: '',
              targetProgress: 0.0,
            ),
          ),
        );
        unawaited(_silentRefresh());
        return;
    }
  }

  bool _isEventDateToday(Object? rawDate) {
    final raw = rawDate?.toString().trim() ?? '';
    if (raw.isEmpty) return true;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return true;
    final now = DateTime.now();
    return parsed.year == now.year &&
        parsed.month == now.month &&
        parsed.day == now.day;
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
