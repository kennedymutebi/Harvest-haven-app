import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_unread_notification_count.dart';

/// App-wide source of truth for the member's unread notification badge count.
///
/// State is `int?`:
/// - `null` before the first real backend sync (allowing isolated widget tests
///   to render their passed `unreadCount` prop unchanged).
/// - `int` once synced from `GET /api/mobile/notifications/unread-count/` or
///   updated by real-time events / local mark-read actions.
class UnreadCountCubit extends Cubit<int?> {
  UnreadCountCubit({
    required GetUnreadNotificationCount getUnreadCount,
    RealtimeService? realtimeService,
  })  : _getUnreadCount = getUnreadCount,
        super(null) {
    _realtimeSub = realtimeService?.events.listen(_handleRealtimeEvent);
  }

  final GetUnreadNotificationCount _getUnreadCount;
  StreamSubscription<RealtimeEvent>? _realtimeSub;

  /// Fetches the authoritative count from `GET /notifications/unread-count/`.
  Future<void> refresh() async {
    final result = await _getUnreadCount();
    if (isClosed) return;
    result.fold(
      (_) {},
      (count) => emit(count < 0 ? 0 : count),
    );
  }

  void setCount(int count) {
    if (isClosed) return;
    emit(count < 0 ? 0 : count);
  }

  void increment() {
    if (isClosed) return;
    emit((state ?? 0) + 1);
  }

  void decrement() {
    if (isClosed) return;
    final current = state;
    if (current == null) return;
    emit(current > 0 ? current - 1 : 0);
  }

  void reset() {
    if (isClosed) return;
    emit(null);
  }

  void _handleRealtimeEvent(RealtimeEvent event) {
    if (isClosed) return;
    if (event.type == RealtimeEventType.notificationCreated) {
      final explicit = event.data['unread_count'];
      if (explicit is int) {
        emit(explicit < 0 ? 0 : explicit);
      } else {
        emit((state ?? 0) + 1);
      }
    } else if (event.type == RealtimeEventType.notificationRead) {
      final explicit = event.data['unread_count'];
      if (explicit is int) {
        emit(explicit < 0 ? 0 : explicit);
      } else if (event.data['all'] == true) {
        emit(0);
      } else if (state != null) {
        emit(state! > 0 ? state! - 1 : 0);
      }
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
