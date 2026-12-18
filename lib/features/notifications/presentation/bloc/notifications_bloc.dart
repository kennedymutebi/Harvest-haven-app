import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_notifications.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';

// ---------- events ----------
sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsRequested extends NotificationsEvent {
  const NotificationsRequested();
}

class NotificationReadMarked extends NotificationsEvent {
  const NotificationReadMarked(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

class AllNotificationsReadMarked extends NotificationsEvent {
  const AllNotificationsReadMarked();
}

class _RealtimeNotificationsEventReceived extends NotificationsEvent {
  const _RealtimeNotificationsEventReceived(this.event);
  final RealtimeEvent event;

  @override
  List<Object?> get props => [event];
}

// ---------- state ----------
class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = ViewStatus.initial,
    this.items,
    this.message,
  });

  final ViewStatus status;
  final List<AppNotification>? items;
  final String? message;

  int get unreadCount =>
      (items ?? const <AppNotification>[]).where((n) => !n.isRead).length;

  /// [message] is not carried forward so stale errors clear automatically.
  NotificationsState copyWith({
    ViewStatus? status,
    List<AppNotification>? items,
    String? message,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        items: items ?? this.items,
        message: message,
      );

  @override
  List<Object?> get props => [status, items, message];
}

// ---------- bloc ----------
class NotificationsBloc
    extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required GetNotifications getNotifications,
    MarkNotificationRead? markNotificationRead,
    MarkAllNotificationsRead? markAllNotificationsRead,
    UnreadCountCubit? unreadCountCubit,
    RealtimeService? realtimeService,
  })  : _getNotifications = getNotifications,
        _markNotificationRead = markNotificationRead,
        _markAllNotificationsRead = markAllNotificationsRead,
        _unreadCountCubit = unreadCountCubit,
        _realtimeService = realtimeService,
        super(const NotificationsState()) {
    on<NotificationsRequested>(_onNotificationsRequested);
    on<NotificationReadMarked>(_onReadMarked);
    on<AllNotificationsReadMarked>(_onAllReadMarked);
    on<_RealtimeNotificationsEventReceived>(_onRealtimeEvent);
    _realtimeSub = realtimeService?.events.listen((ev) {
      if (!isClosed) {
        add(_RealtimeNotificationsEventReceived(ev));
      }
    });
  }

  final GetNotifications _getNotifications;
  final MarkNotificationRead? _markNotificationRead;
  final MarkAllNotificationsRead? _markAllNotificationsRead;
  final UnreadCountCubit? _unreadCountCubit;
  final RealtimeService? _realtimeService;
  StreamSubscription<RealtimeEvent>? _realtimeSub;

  Future<void> _onNotificationsRequested(
    NotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getNotifications();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (items) {
        emit(state.copyWith(status: ViewStatus.success, items: items));
        final unread = items.where((n) => !n.isRead).length;
        _unreadCountCubit?.setCount(unread);
      },
    );
  }

  Future<void> _onReadMarked(
    NotificationReadMarked event,
    Emitter<NotificationsState> emit,
  ) async {
    final current = state.items;
    if (current == null) return;
    final wasUnread = current.any((n) => n.id == event.id && !n.isRead);
    final updated = current
        .map((n) => n.id == event.id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    final nextUnread = updated.where((n) => !n.isRead).length;
    emit(state.copyWith(items: updated));
    if (wasUnread) {
      _unreadCountCubit?.setCount(nextUnread);
      _realtimeService?.emitEvent(
        RealtimeEvent(
          type: RealtimeEventType.notificationRead,
          data: {'id': event.id, 'unread_count': nextUnread},
        ),
      );
    }
    // Fire backend call even if user navigates away immediately.
    await _markNotificationRead?.call(event.id);
    if (wasUnread) {
      unawaited(_unreadCountCubit?.refresh());
    }
  }

  Future<void> _onAllReadMarked(
    AllNotificationsReadMarked event,
    Emitter<NotificationsState> emit,
  ) async {
    final current = state.items;
    if (current == null) return;
    final updated =
        current.map((n) => n.copyWith(isRead: true)).toList(growable: false);
    emit(state.copyWith(items: updated));
    _unreadCountCubit?.setCount(0);
    _realtimeService?.emitEvent(
      const RealtimeEvent(
        type: RealtimeEventType.notificationRead,
        data: {'all': true, 'unread_count': 0},
      ),
    );
    await _markAllNotificationsRead?.call();
    unawaited(_unreadCountCubit?.refresh());
  }

  void _onRealtimeEvent(
    _RealtimeNotificationsEventReceived wrapper,
    Emitter<NotificationsState> emit,
  ) {
    final event = wrapper.event;

    if (event.type == RealtimeEventType.notificationCreated) {
      final incoming = AppNotificationModel.fromJson(event.data);
      if (incoming.id.isEmpty) return;
      final existing = state.items ?? const <AppNotification>[];
      if (existing.any((n) => n.id == incoming.id)) return;
      emit(
        state.copyWith(
          status: ViewStatus.success,
          items: [incoming, ...existing],
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.notificationRead) {
      final existing = state.items;
      if (existing == null) return;
      final markAll = JsonParsers.parseBool(event.data['all']);
      final targetId = JsonParsers.parseString(event.data['id']);
      final updated = existing
          .map(
            (n) => (markAll || n.id == targetId) ? n.copyWith(isRead: true) : n,
          )
          .toList(growable: false);
      emit(state.copyWith(items: updated));
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
