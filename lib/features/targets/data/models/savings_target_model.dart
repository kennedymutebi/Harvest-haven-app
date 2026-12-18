import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// JSON model for [SavingsTarget] (`/api/mobile/targets/`).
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
    return SavingsTargetModel(
      id: JsonParsers.parseString(json['id']),
      name: JsonParsers.parseString(json['name']),
      savedAmount: JsonParsers.parseInt(json['saved_amount']),
      targetAmount: JsonParsers.parseInt(json['target_amount']),
      category: parseCategory(JsonParsers.parseNullableString(json['category'])),
      targetDate: JsonParsers.parseNullableDateTime(json['target_date']),
      isPriority: JsonParsers.parseBool(json['is_priority']),
      isDraft: JsonParsers.parseBool(json['is_draft']),
      statusCaption: JsonParsers.parseNullableString(
        json['status_caption'],
        emptyAsNull: true,
      ),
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

/// JSON model for [TargetsOverview] (`GET /api/mobile/targets/`).
class TargetsOverviewModel extends TargetsOverview {
  const TargetsOverviewModel({
    required super.targets,
    super.drafts = const [],
    super.unreadNotifications = 0,
  });

  factory TargetsOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawTargets = JsonParsers.extractMapList(json, const ['targets']);
    final rawDrafts = JsonParsers.extractMapList(json, const ['drafts']);
    return TargetsOverviewModel(
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
      targets: rawTargets
          .map(SavingsTargetModel.fromJson)
          .toList(growable: false),
      drafts: rawDrafts
          .map(SavingsTargetModel.fromJson)
          .toList(growable: false),
    );
  }
}
