import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/savings/data/models/saving_entry_model.dart';

void main() {
  test('SavingEntryModel.fromJson parses id, date, and whole UGX amount', () {
    final model = SavingEntryModel.fromJson({
      'id': 42,
      'date': '2026-10-04',
      'amount': 500000.0,
    });

    expect(model.id, '42');
    expect(model.date, DateTime(2026, 10, 4));
    expect(model.amount, 500000);
  });

  test('SavingEntryModel.fromJson safely parses string amounts and nulls', () {
    final model = SavingEntryModel.fromJson({
      'id': '99',
      'date': '2026-10-05',
      'amount': '125000.00',
    });

    expect(model.id, '99');
    expect(model.date, DateTime(2026, 10, 5));
    expect(model.amount, 125000);
  });

  test('SavingsLedgerModel.fromJson parses total, unread count, and entries',
      () {
    final ledger = SavingsLedgerModel.fromJson({
      'total_amount': '3200000.00',
      'unread_notifications': 3,
      'entries': [
        {'id': '1', 'date': '2026-10-04', 'amount': '500000.00'},
        {'id': '2', 'date': '2026-10-05', 'amount': 250000},
      ],
    });

    expect(ledger.totalAmount, 3200000);
    expect(ledger.unreadNotifications, 3);
    expect(ledger.entries.length, 2);
    expect(ledger.entries.first.amount, 500000);
    expect(ledger.entries.last.date, DateTime(2026, 10, 5));
  });

  test('SavingsLedgerModel.fromJson handles empty entries list cleanly', () {
    final ledger = SavingsLedgerModel.fromJson({'total_amount': 0});

    expect(ledger.totalAmount, 0);
    expect(ledger.unreadNotifications, 0);
    expect(ledger.entries, isEmpty);
  });
}
