import 'package:equatable/equatable.dart';

enum TransactionType { deposit, withdrawal }

/// A single transaction item shown on `TransactionReportPage`.
class TransactionEntry extends Equatable {
  const TransactionEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.dateGroup,
    this.date,
    this.subtitle,
  });

  final String id;
  final TransactionType type;
  final String title; // e.g. "Withdraw", "Deposit"
  final int amount; // whole UGX amount
  final String dateGroup; // e.g. "Today", "Yesterday"
  final DateTime? date; // calendar date of transaction
  final String? subtitle; // e.g. "Successfully"

  @override
  List<Object?> get props => [id, type, title, amount, dateGroup, date, subtitle];
}

/// Complete payload for the Transaction Report screen.
class TransactionReport extends Equatable {
  const TransactionReport({
    required this.entries,
    this.unreadNotifications = 0,
  });

  final List<TransactionEntry> entries;
  final int unreadNotifications;

  @override
  List<Object?> get props => [entries, unreadNotifications];
}
