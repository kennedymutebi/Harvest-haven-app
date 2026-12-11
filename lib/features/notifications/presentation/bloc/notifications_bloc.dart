import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_notifications.dart';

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
  NotificationsBloc({required GetNotifications getNotifications})
      : _getNotifications = getNotifications,
        super(const NotificationsState()) {
    on<NotificationsRequested>(_onNotificationsRequested);
    on<NotificationReadMarked>(_onReadMarked);
  }

  final GetNotifications _getNotifications;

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
      (items) => emit(
        state.copyWith(status: ViewStatus.success, items: items),
      ),
    );
  }

  void _onReadMarked(
    NotificationReadMarked event,
    Emitter<NotificationsState> emit,
  ) {
    final current = state.items;
    if (current == null) return;
    final updated = current
        .map((n) => n.id == event.id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    emit(state.copyWith(items: updated));
  }
}
