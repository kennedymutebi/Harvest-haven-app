import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/transaction_entry_model.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';

void main() {
  test('TransactionEntryModel.fromJson parses withdrawal and deposit items',
      () {
    final withdrawal = TransactionEntryModel.fromJson({
      'id': 1,
      'type': 'withdrawal',
      'title': 'Withdraw',
      'subtitle': 'Successfully',
      'amount': '3000280.00',
      'date_group': 'Today',
    });
    final deposit = TransactionEntryModel.fromJson({
      'id': '2',
      'type': 'deposit',
      'amount': 2001200.0,
      'date_group': 'Yesterday',
      'subtitle': '',
    });

    expect(withdrawal.id, '1');
    expect(withdrawal.type, TransactionType.withdrawal);
    expect(withdrawal.title, 'Withdraw');
    expect(withdrawal.subtitle, 'Successfully');
    expect(withdrawal.amount, 3000280);
    expect(withdrawal.dateGroup, 'Today');

    expect(deposit.type, TransactionType.deposit);
    expect(deposit.title, 'Deposit');
    expect(deposit.amount, 2001200);
    expect(deposit.subtitle, isNull);
  });

  test('TransactionReportModel.fromJson parses entries and unread count', () {
    final report = TransactionReportModel.fromJson({
      'unread_notifications': '3',
      'entries': [
        {
          'id': '1',
          'type': 'deposit',
          'amount': '50000.00',
          'date_group': 'Today',
        },
      ],
    });

    expect(report.unreadNotifications, 3);
    expect(report.entries.length, 1);
    expect(report.entries.first.amount, 50000);
  });
}
