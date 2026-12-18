import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Values mirror Figma `Transaction Report (1).png` and `Transaction Report.png`.
class TargetsFakeDataSource implements TargetsRemoteDataSource {
  TargetsFakeDataSource({this.delay = const Duration(milliseconds: 500)});
  final Duration delay;

  int _nextId = 100;

  // DEVELOPMENT SAMPLE TARGETS matching Transaction Report (1).png.
  final List<SavingsTargetModel> _targets = [
    SavingsTargetModel(
      id: 't-1',
      name: 'School Fees 2025',
      savedAmount: 2800,
      targetAmount: 3500,
      category: TargetCategory.education,
      targetDate: DateTime(2026, 9, 15),
      isPriority: true,
      statusCaption: 'reached',
    ),
    const SavingsTargetModel(
      id: 't-2',
      name: 'Emergency Fund',
      savedAmount: 7200,
      targetAmount: 10000,
      category: TargetCategory.emergency,
      statusCaption: 'secured',
    ),
    SavingsTargetModel(
      id: 't-3',
      name: 'Medical Reserve',
      savedAmount: 4250,
      targetAmount: 8500,
      category: TargetCategory.billsAndDebt,
      targetDate: DateTime(2026, 12, 1),
      statusCaption: 'reached',
    ),
  ];

  // DEVELOPMENT SAMPLE DRAFTS matching "Drafts (2)" in Transaction Report.png.
  final List<SavingsTargetModel> _drafts = [
    SavingsTargetModel(
      id: 'd-1',
      name: 'Rainy Day Fund',
      savedAmount: 0,
      targetAmount: 4500,
      category: TargetCategory.emergency,
      targetDate: DateTime(2026, 9, 30),
      isPriority: true,
      isDraft: true,
    ),
    SavingsTargetModel(
      id: 'd-2',
      name: 'Farm Equipment',
      savedAmount: 0,
      targetAmount: 12000,
      category: TargetCategory.general,
      targetDate: DateTime(2026, 11, 20),
      isDraft: true,
    ),
  ];

  /// Mirrors backend `select_dashboard_primary_target`:
  /// priority published targets first (oldest first), else first published
  /// target, or `null` when no active targets remain.
  SavingsTargetModel? get primaryTarget {
    SavingsTargetModel? firstPublished;
    for (final target in _targets) {
      if (target.isDraft) continue;
      if (target.isPriority) return target;
      firstPublished ??= target;
    }
    return firstPublished;
  }

  void _insertInBackendOrder(SavingsTargetModel item) {
    if (item.isPriority) {
      final firstNonPriority = _targets.indexWhere((t) => !t.isPriority);
      if (firstNonPriority == -1) {
        _targets.add(item);
      } else {
        _targets.insert(firstNonPriority, item);
      }
    } else {
      _targets.add(item);
    }
  }

  @override
  Future<TargetsOverviewModel> getTargets() async {
    await Future<void>.delayed(delay);
    return TargetsOverviewModel(
      unreadNotifications: 3,
      targets: List<SavingsTargetModel>.unmodifiable(_targets),
      drafts: List<SavingsTargetModel>.unmodifiable(_drafts),
    );
  }

  @override
  Future<SavingsTargetModel> createTarget(TargetDraftParams params) async {
    await Future<void>.delayed(delay);
    final created = SavingsTargetModel(
      id: 't-${_nextId++}',
      name: params.name,
      savedAmount: 0,
      targetAmount: params.targetAmount,
      category: params.category,
      targetDate: params.targetDate,
      isPriority: params.isPriority,
      statusCaption:
          params.category == TargetCategory.emergency ? 'secured' : 'reached',
    );
    _insertInBackendOrder(created);
    return created;
  }

  @override
  Future<SavingsTargetModel> updateTarget(
    String targetId,
    TargetDraftParams params,
  ) async {
    await Future<void>.delayed(delay);
    final idx = _targets.indexWhere((t) => t.id == targetId);
    final existing = idx >= 0 ? _targets[idx] : null;
    final updated = SavingsTargetModel(
      id: targetId,
      name: params.name,
      savedAmount: existing?.savedAmount ?? 0,
      targetAmount: params.targetAmount,
      category: params.category,
      targetDate: params.targetDate,
      isPriority: params.isPriority,
      statusCaption:
          params.category == TargetCategory.emergency ? 'secured' : 'reached',
    );
    if (idx >= 0) {
      _targets.removeAt(idx);
    }
    _insertInBackendOrder(updated);
    return updated;
  }

  @override
  Future<void> deleteTarget(String targetId) async {
    await Future<void>.delayed(delay);
    _targets.removeWhere((t) => t.id == targetId);
    _drafts.removeWhere((d) => d.id == targetId);
  }

  @override
  Future<SavingsTargetModel> saveDraft(TargetDraftParams params) async {
    await Future<void>.delayed(delay);
    final draft = SavingsTargetModel(
      id: 'd-${_nextId++}',
      name: params.name,
      savedAmount: 0,
      targetAmount: params.targetAmount,
      category: params.category,
      targetDate: params.targetDate,
      isPriority: params.isPriority,
      isDraft: true,
    );
    _drafts.insert(0, draft);
    return draft;
  }
}
