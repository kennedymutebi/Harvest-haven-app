import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/create_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/get_targets.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/save_target_draft.dart';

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

class TargetSubmissionCleared extends TargetsEvent {
  const TargetSubmissionCleared();
}

// ---------- state ----------
enum TargetSubmissionAction { none, created, draftSaved }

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
  })  : _getTargets = getTargets,
        _createTarget = createTarget,
        _saveTargetDraft = saveTargetDraft,
        super(const TargetsState()) {
    on<TargetsRequested>(_onTargetsRequested);
    on<TargetFilterChanged>(_onFilterChanged);
    on<TargetSortCycled>(_onSortCycled);
    on<TargetCreatedRequested>(_onCreateTarget);
    on<TargetDraftSavedRequested>(_onSaveDraft);
    on<TargetSubmissionCleared>(_onClearSubmission);
  }

  final GetTargets _getTargets;
  final CreateTarget _createTarget;
  final SaveTargetDraft _saveTargetDraft;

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
        final updatedTargets = [
          if (created.isPriority) created,
          ...?current?.targets,
          if (!created.isPriority) created,
        ];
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
        final updatedDrafts = [draft, ...?current?.drafts];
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
}
