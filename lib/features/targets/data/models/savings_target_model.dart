import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// JSON model for [SavingsTarget].
///
/// Expected item JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "id": "t-1",
///   "name": "School Fees 2025",
///   "saved_amount": 28000,
///   "target_amount": 35000,
///   "category": "education",
///   "target_date": "2026-09-30",
///   "is_priority": true,
///   "is_draft": false,
///   "status_caption": "reached"
/// }
/// ```
class SavingsTargetModel extends SavingsTarget {
  const SavingsTargetModel({
    required super.id,
    required super.name,
    required super.savedAmount,
    required super.targetAmount,
    required super.category,
    super.targetDate,
    super.isPriority = false,
    super.isDraft = false,
    super.statusCaption,
  });

  factory SavingsTargetModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['target_date'] as String?;
    return SavingsTargetModel(
      id: json['id'].toString(),
      name: json['name'] as String,
      savedAmount: ((json['saved_amount'] as num?) ?? 0).toInt(),
      targetAmount: (json['target_amount'] as num).toInt(),
      category: parseCategory(json['category'] as String?),
      targetDate:
          rawDate != null && rawDate.isNotEmpty ? DateTime.parse(rawDate) : null,
      isPriority: (json['is_priority'] as bool?) ?? false,
      isDraft: (json['is_draft'] as bool?) ?? false,
      statusCaption: json['status_caption'] as String?,
    );
  }

  static TargetCategory parseCategory(String? value) {
    return switch ((value ?? '').toLowerCase()) {
      'emergency' => TargetCategory.emergency,
      'education' => TargetCategory.education,
      'bills_and_debt' || 'bills' => TargetCategory.billsAndDebt,
      _ => TargetCategory.general,
    };
  }

  static String categoryToApi(TargetCategory category) {
    return switch (category) {
      TargetCategory.emergency => 'emergency',
      TargetCategory.education => 'education',
      TargetCategory.billsAndDebt => 'bills_and_debt',
      TargetCategory.general => 'general',
    };
  }
}

/// JSON model for [TargetsOverview].
///
/// Expected response JSON shape:
/// ```json
/// {
///   "unread_notifications": 3,
///   "targets": [ ... ],
///   "drafts": [ ... ]
/// }
/// ```
class TargetsOverviewModel extends TargetsOverview {
  const TargetsOverviewModel({
    required super.targets,
    super.drafts = const [],
    super.unreadNotifications = 0,
  });

  factory TargetsOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawTargets = (json['targets'] as List<dynamic>? ?? const []);
    final rawDrafts = (json['drafts'] as List<dynamic>? ?? const []);
    return TargetsOverviewModel(
      unreadNotifications:
          ((json['unread_notifications'] as num?) ?? 0).toInt(),
      targets: rawTargets
          .map((e) => SavingsTargetModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      drafts: rawDrafts
          .map((e) => SavingsTargetModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
