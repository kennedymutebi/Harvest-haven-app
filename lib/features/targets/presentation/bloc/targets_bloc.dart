import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/create_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/delete_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/get_targets.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/save_target_draft.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/update_target.dart';

// ---------- events ----------
sealed class TargetsEvent extends Equatable {
  const TargetsEvent();
  @override
  List<Object?> get props => [];
}

class TargetsRequested extends TargetsEvent {
  const TargetsRequested();
}

class TargetFilterChanged extends TargetsEvent {
  const TargetFilterChanged(this.filter);
  final TargetFilter filter;

  @override
  List<Object?> get props => [filter];
}

class TargetSortCycled extends TargetsEvent {
  const TargetSortCycled();
}

class TargetCreatedRequested extends TargetsEvent {
  const TargetCreatedRequested(this.params);
  final TargetDraftParams params;

  @override
  List<Object?> get props => [params];
}

class TargetDraftSavedRequested extends TargetsEvent {
  const TargetDraftSavedRequested(this.params);
  final TargetDraftParams params;

  @override
  List<Object?> get props => [params];
}

class TargetUpdatedRequested extends TargetsEvent {
  const TargetUpdatedRequested({
    required this.targetId,
    required this.params,
  });
  final String targetId;
  final TargetDraftParams params;

  @override
  List<Object?> get props => [targetId, params];
}

class TargetDeletedRequested extends TargetsEvent {
  const TargetDeletedRequested(this.targetId);
  final String targetId;

  @override
  List<Object?> get props => [targetId];
}

class TargetSubmissionCleared extends TargetsEvent {
  const TargetSubmissionCleared();
}

class _RealtimeTargetsEventReceived extends TargetsEvent {
  const _RealtimeTargetsEventReceived(this.event);
  final RealtimeEvent event;

  @override
  List<Object?> get props => [event];
}

// ---------- state ----------
enum TargetSubmissionAction { none, created, updated, deleted, draftSaved }

class TargetsState extends Equatable {
  const TargetsState({
    this.status = ViewStatus.initial,
    this.overview,
    this.filter = TargetFilter.all,
    this.sort = TargetSort.defaultOrder,
    this.submitStatus = ViewStatus.initial,
    this.lastAction = TargetSubmissionAction.none,
    this.lastSubmittedTarget,
    this.message,
  });

  final ViewStatus status;
  final TargetsOverview? overview;
  final TargetFilter filter;
  final TargetSort sort;
  final ViewStatus submitStatus;
  final TargetSubmissionAction lastAction;
  final SavingsTarget? lastSubmittedTarget;
  final String? message;

  List<SavingsTarget> get filteredTargets {
    final all = overview?.targets ?? const <SavingsTarget>[];
    final filtered = switch (filter) {
      TargetFilter.all => List<SavingsTarget>.from(all),
      TargetFilter.inProgress => all.where((t) => !t.isCompleted).toList(),
      TargetFilter.completed => all.where((t) => t.isCompleted).toList(),
    };
    switch (sort) {
      case TargetSort.defaultOrder:
        break;
      case TargetSort.highestProgress:
        filtered.sort((a, b) => b.progress.compareTo(a.progress));
      case TargetSort.nearestDueDate:
        filtered.sort((a, b) {
          if (a.targetDate == null && b.targetDate == null) return 0;
          if (a.targetDate == null) return 1;
          if (b.targetDate == null) return -1;
          return a.targetDate!.compareTo(b.targetDate!);
        });
    }
    return filtered;
  }

  /// [message] is not carried forward so stale errors/notices clear.
  TargetsState copyWith({
    ViewStatus? status,
    TargetsOverview? overview,
    TargetFilter? filter,
    TargetSort? sort,
    ViewStatus? submitStatus,
    TargetSubmissionAction? lastAction,
    SavingsTarget? lastSubmittedTarget,
    String? message,
  }) =>
      TargetsState(
        status: status ?? this.status,
        overview: overview ?? this.overview,
        filter: filter ?? this.filter,
        sort: sort ?? this.sort,
        submitStatus: submitStatus ?? this.submitStatus,
        lastAction: lastAction ?? this.lastAction,
        lastSubmittedTarget: lastSubmittedTarget ?? this.lastSubmittedTarget,
        message: message,
      );

  @override
  List<Object?> get props => [
        status,
        overview,
        filter,
        sort,
        submitStatus,
        lastAction,
        lastSubmittedTarget,
        message,
      ];
}

// ---------- bloc ----------
class TargetsBloc extends Bloc<TargetsEvent, TargetsState> {
  TargetsBloc({
    required GetTargets getTargets,
    required CreateTarget createTarget,
    required SaveTargetDraft saveTargetDraft,
    UpdateTarget? updateTarget,
    DeleteTarget? deleteTarget,
    RealtimeService? realtimeService,
  })  : _getTargets = getTargets,
        _createTarget = createTarget,
        _saveTargetDraft = saveTargetDraft,
        _updateTarget = updateTarget,
        _deleteTarget = deleteTarget,
        _realtimeService = realtimeService,
        super(const TargetsState()) {
    on<TargetsRequested>(_onTargetsRequested);
    on<TargetFilterChanged>(_onFilterChanged);
    on<TargetSortCycled>(_onSortCycled);
    on<TargetCreatedRequested>(_onCreateTarget);
    on<TargetUpdatedRequested>(_onUpdateTarget);
    on<TargetDeletedRequested>(_onDeleteTarget);
    on<TargetDraftSavedRequested>(_onSaveDraft);
    on<TargetSubmissionCleared>(_onClearSubmission);
    on<_RealtimeTargetsEventReceived>(_onRealtimeEvent);
    _realtimeSub = realtimeService?.events.listen((ev) {
      if (!isClosed) {
        add(_RealtimeTargetsEventReceived(ev));
      }
    });
  }

  final GetTargets _getTargets;
  final CreateTarget _createTarget;
  final SaveTargetDraft _saveTargetDraft;
  final UpdateTarget? _updateTarget;
  final DeleteTarget? _deleteTarget;
  final RealtimeService? _realtimeService;
  StreamSubscription<RealtimeEvent>? _realtimeSub;

  /// Mirrors backend `select_dashboard_primary_target`:
  /// active published targets only (`!isDraft`), priority targets first
  /// (oldest first, matching backend `(not is_priority, created_at, id)` order),
  /// otherwise the first active published target, or `null` when none remain.
  static SavingsTarget? selectPrimaryTarget(List<SavingsTarget> targets) {
    SavingsTarget? firstPublished;
    for (final target in targets) {
      if (target.isDraft) continue;
      if (target.isPriority) return target;
      firstPublished ??= target;
    }
    return firstPublished;
  }

  /// Inserts or replaces [item] while preserving backend order:
  /// existing priority targets stay ahead of newer priority targets, and all
  /// priority targets stay ahead of non-priority targets.
  static List<SavingsTarget> _mergeInBackendOrder(
    List<SavingsTarget> current,
    SavingsTarget item,
  ) {
    final withoutItem =
        current.where((t) => t.id != item.id).toList(growable: false);
    if (item.isPriority) {
      final firstNonPriority = withoutItem.indexWhere((t) => !t.isPriority);
      if (firstNonPriority == -1) {
        return [...withoutItem, item];
      }
      return [
        ...withoutItem.sublist(0, firstNonPriority),
        item,
        ...withoutItem.sublist(firstNonPriority),
      ];
    }
    return [...withoutItem, item];
  }

  void _emitLocalTargetSync(
    String eventType, {
    required List<SavingsTarget> targets,
    String? targetId,
  }) {
    final primary = selectPrimaryTarget(targets);
    _realtimeService?.emitEvent(
      RealtimeEvent(
        type: eventType,
        data: <String, dynamic>{
          if (targetId != null) 'id': targetId,
          'local_sync': true,
          'next_target_name': primary?.name ?? '',
          'next_target_progress': primary?.progress ?? 0.0,
        },
      ),
    );
  }

  Future<void> _onTargetsRequested(
    TargetsRequested event,
    Emitter<TargetsState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getTargets();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (overview) => emit(
        state.copyWith(status: ViewStatus.success, overview: overview),
      ),
    );
  }

  void _onFilterChanged(
    TargetFilterChanged event,
    Emitter<TargetsState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onSortCycled(TargetSortCycled event, Emitter<TargetsState> emit) {
    final next = switch (state.sort) {
      TargetSort.defaultOrder => TargetSort.highestProgress,
      TargetSort.highestProgress => TargetSort.nearestDueDate,
      TargetSort.nearestDueDate => TargetSort.defaultOrder,
    };
    emit(state.copyWith(sort: next));
  }

  Future<void> _onCreateTarget(
    TargetCreatedRequested event,
    Emitter<TargetsState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: ViewStatus.loading,
        lastAction: TargetSubmissionAction.none,
      ),
    );
    final result = await _createTarget(event.params);
    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (created) {
        final current = state.overview;
        final updatedTargets = _mergeInBackendOrder(
          current?.targets ?? const <SavingsTarget>[],
          created,
        );
        emit(
          state.copyWith(
            submitStatus: ViewStatus.success,
            lastAction: TargetSubmissionAction.created,
            lastSubmittedTarget: created,
            overview: TargetsOverview(
              targets: updatedTargets,
              drafts: current?.drafts ?? const [],
              unreadNotifications: current?.unreadNotifications ?? 0,
            ),
          ),
        );
        _emitLocalTargetSync(
          RealtimeEventType.targetCreated,
          targets: updatedTargets,
          targetId: created.id,
        );
      },
    );
  }

  Future<void> _onUpdateTarget(
    TargetUpdatedRequested event,
    Emitter<TargetsState> emit,
  ) async {
    final updateTarget = _updateTarget;
    if (updateTarget == null) {
      emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: 'Editing targets is not configured.',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        submitStatus: ViewStatus.loading,
        lastAction: TargetSubmissionAction.none,
      ),
    );
    final result = await updateTarget(event.targetId, event.params);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (updated) async {
        final current = state.overview;
        var nextOverview = TargetsOverview(
          targets: _mergeInBackendOrder(
            current?.targets ?? const <SavingsTarget>[],
            updated,
          ),
          drafts: current?.drafts ?? const [],
          unreadNotifications: current?.unreadNotifications ?? 0,
        );
        try {
          final refreshed = await _getTargets();
          refreshed.fold((_) {}, (ov) => nextOverview = ov);
        } catch (_) {
          // Keep locally updated overview if background refresh is unavailable.
        }
        emit(
          state.copyWith(
            submitStatus: ViewStatus.success,
            lastAction: TargetSubmissionAction.updated,
            lastSubmittedTarget: updated,
            message: 'Target updated',
            overview: nextOverview,
          ),
        );
        _emitLocalTargetSync(
          RealtimeEventType.targetUpdated,
          targets: nextOverview.targets,
          targetId: updated.id,
        );
      },
    );
  }

  Future<void> _onDeleteTarget(
    TargetDeletedRequested event,
    Emitter<TargetsState> emit,
  ) async {
    final deleteTarget = _deleteTarget;
    if (deleteTarget == null) {
      emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: 'Deleting targets is not configured.',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        submitStatus: ViewStatus.loading,
        lastAction: TargetSubmissionAction.none,
      ),
    );
    final result = await deleteTarget(event.targetId);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (_) async {
        final current = state.overview;
        var nextOverview = TargetsOverview(
          targets: (current?.targets ?? const <SavingsTarget>[])
              .where((t) => t.id != event.targetId)
              .toList(growable: false),
          drafts: (current?.drafts ?? const <SavingsTarget>[])
              .where((d) => d.id != event.targetId)
              .toList(growable: false),
          unreadNotifications: current?.unreadNotifications ?? 0,
        );
        try {
          final refreshed = await _getTargets();
          refreshed.fold((_) {}, (ov) => nextOverview = ov);
        } catch (_) {
          // Keep locally updated overview if background refresh is unavailable.
        }
        emit(
          state.copyWith(
            submitStatus: ViewStatus.success,
            lastAction: TargetSubmissionAction.deleted,
            message: 'Target deleted',
            overview: nextOverview,
          ),
        );
        _emitLocalTargetSync(
          RealtimeEventType.targetDeleted,
          targets: nextOverview.targets,
          targetId: event.targetId,
        );
      },
    );
  }

  Future<void> _onSaveDraft(
    TargetDraftSavedRequested event,
    Emitter<TargetsState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: ViewStatus.loading,
        lastAction: TargetSubmissionAction.none,
      ),
    );
    final result = await _saveTargetDraft(event.params);
    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (draft) {
        final current = state.overview;
        final existing = (current?.drafts ?? const <SavingsTarget>[])
            .where((d) => d.id != draft.id)
            .toList(growable: false);
        final updatedDrafts = [draft, ...existing];
        emit(
          state.copyWith(
            submitStatus: ViewStatus.success,
            lastAction: TargetSubmissionAction.draftSaved,
            lastSubmittedTarget: draft,
            message: 'Draft saved',
            overview: TargetsOverview(
              targets: current?.targets ?? const [],
              drafts: updatedDrafts,
              unreadNotifications: current?.unreadNotifications ?? 0,
            ),
          ),
        );
      },
    );
  }

  void _onClearSubmission(
    TargetSubmissionCleared event,
    Emitter<TargetsState> emit,
  ) {
    emit(
      state.copyWith(
        submitStatus: ViewStatus.initial,
        lastAction: TargetSubmissionAction.none,
      ),
    );
  }

  void _onRealtimeEvent(
    _RealtimeTargetsEventReceived wrapper,
    Emitter<TargetsState> emit,
  ) {
    final event = wrapper.event;
    if (JsonParsers.parseBool(event.data['local_sync'])) return;
    final current = state.overview;
    if (current == null) return;

    if (event.type == RealtimeEventType.notificationCreated) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : current.unreadNotifications + 1;
      emit(
        state.copyWith(
          overview: TargetsOverview(
            targets: current.targets,
            drafts: current.drafts,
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
          overview: TargetsOverview(
            targets: current.targets,
            drafts: current.drafts,
            unreadNotifications: nextUnread,
          ),
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.targetDeleted) {
      final id = JsonParsers.parseString(event.data['id']);
      if (id.isEmpty) return;
      emit(
        state.copyWith(
          overview: TargetsOverview(
            targets: current.targets.where((t) => t.id != id).toList(growable: false),
            drafts: current.drafts.where((d) => d.id != id).toList(growable: false),
            unreadNotifications: current.unreadNotifications,
          ),
        ),
      );
      return;
    }

    if (event.type == RealtimeEventType.targetCreated ||
        event.type == RealtimeEventType.targetUpdated ||
        event.type == RealtimeEventType.targetContributed) {
      final rawTarget = event.data['target'] is Map
          ? Map<String, dynamic>.from(event.data['target'] as Map)
          : event.data;
      final parsed = SavingsTargetModel.fromJson(rawTarget);
      if (parsed.id.isEmpty) return;

      final remainingTargets =
          current.targets.where((t) => t.id != parsed.id).toList(growable: false);
      final remainingDrafts =
          current.drafts.where((d) => d.id != parsed.id).toList(growable: false);

      final nextTargets = parsed.isDraft
          ? remainingTargets
          : [
              if (parsed.isPriority) parsed,
              ...remainingTargets,
              if (!parsed.isPriority) parsed,
            ];
      final nextDrafts = parsed.isDraft ? [parsed, ...remainingDrafts] : remainingDrafts;

      emit(
        state.copyWith(
          overview: TargetsOverview(
            targets: nextTargets,
            drafts: nextDrafts,
            unreadNotifications: current.unreadNotifications,
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
