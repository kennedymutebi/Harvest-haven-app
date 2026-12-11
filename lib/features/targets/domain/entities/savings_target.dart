import 'package:equatable/equatable.dart';

/// Categories available when creating or viewing a savings target.
enum TargetCategory { emergency, education, billsAndDebt, general }

/// Filter tabs on the Savings Targets overview screen.
enum TargetFilter { all, inProgress, completed }

/// Sort order toggled by the filter-row sort button.
enum TargetSort { defaultOrder, highestProgress, nearestDueDate }

/// A member savings milestone (active, completed, or draft).
class SavingsTarget extends Equatable {
  const SavingsTarget({
    required this.id,
    required this.name,
    required this.savedAmount,
    required this.targetAmount,
    required this.category,
    this.targetDate,
    this.isPriority = false,
    this.isDraft = false,
    this.statusCaption,
  });

  final String id;
  final String name;
  final int savedAmount; // whole UGX
  final int targetAmount; // whole UGX
  final TargetCategory category;
  final DateTime? targetDate; // null = Open Horizon
  final bool isPriority;
  final bool isDraft;
  final String? statusCaption; // e.g. "reached", "secured"

  double get progress =>
      targetAmount <= 0 ? 0.0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  int get progressPercent => (progress * 100).round();

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  @override
  List<Object?> get props => [
        id,
        name,
        savedAmount,
        targetAmount,
        category,
        targetDate,
        isPriority,
        isDraft,
        statusCaption,
      ];
}

/// Complete overview payload for `TargetsPage`.
class TargetsOverview extends Equatable {
  const TargetsOverview({
    required this.targets,
    this.drafts = const [],
    this.unreadNotifications = 0,
  });

  final List<SavingsTarget> targets;
  final List<SavingsTarget> drafts;
  final int unreadNotifications;

  int get totalSaved =>
      targets.fold<int>(0, (sum, t) => sum + t.savedAmount);

  int get totalTarget =>
      targets.fold<int>(0, (sum, t) => sum + t.targetAmount);

  int get totalRemaining =>
      (totalTarget - totalSaved).clamp(0, totalTarget);

  double get totalProgress =>
      totalTarget <= 0 ? 0.0 : (totalSaved / totalTarget).clamp(0.0, 1.0);

  int get totalProgressPercent => (totalProgress * 100).round();

  @override
  List<Object?> get props => [targets, drafts, unreadNotifications];
}

/// Parameters required to create a new savings target or save a draft.
class TargetDraftParams extends Equatable {
  const TargetDraftParams({
    required this.name,
    required this.targetAmount,
    required this.category,
    this.targetDate,
    this.isPriority = false,
  });

  final String name;
  final int targetAmount;
  final TargetCategory category;
  final DateTime? targetDate;
  final bool isPriority;

  @override
  List<Object?> get props =>
      [name, targetAmount, category, targetDate, isPriority];
}
