import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/targets/data/models/savings_target_model.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

void main() {
  test('SavingsTargetModel.fromJson parses all fields and categories', () {
    final model = SavingsTargetModel.fromJson({
      'id': 1,
      'name': 'School Fees 2025',
      'saved_amount': 2800,
      'target_amount': 3500,
      'category': 'education',
      'target_date': '2026-09-15',
      'is_priority': true,
      'is_draft': false,
      'status_caption': 'reached',
    });

    expect(model.id, '1');
    expect(model.name, 'School Fees 2025');
    expect(model.savedAmount, 2800);
    expect(model.targetAmount, 3500);
    expect(model.category, TargetCategory.education);
    expect(model.targetDate, DateTime(2026, 9, 15));
    expect(model.isPriority, isTrue);
    expect(model.progressPercent, 80);
    expect(model.isCompleted, isFalse);
  });

  test('TargetsOverviewModel.fromJson computes consolidated progress totals',
      () {
    final overview = TargetsOverviewModel.fromJson({
      'unread_notifications': 3,
      'targets': [
        {
          'id': 't-1',
          'name': 'School Fees',
          'saved_amount': 2800,
          'target_amount': 3500,
          'category': 'education',
        },
        {
          'id': 't-2',
          'name': 'Emergency Fund',
          'saved_amount': 7200,
          'target_amount': 10000,
          'category': 'emergency',
        },
      ],
      'drafts': [
        {
          'id': 'd-1',
          'name': 'Rainy Day',
          'target_amount': 4500,
          'category': 'emergency',
          'is_draft': true,
        },
      ],
    });

    expect(overview.unreadNotifications, 3);
    expect(overview.totalSaved, 10000);
    expect(overview.totalTarget, 13500);
    expect(overview.totalRemaining, 3500);
    expect(overview.drafts.length, 1);
  });
}
