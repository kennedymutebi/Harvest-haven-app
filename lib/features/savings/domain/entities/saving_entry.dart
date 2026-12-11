import 'package:equatable/equatable.dart';

/// A single saving deposit or withdrawal row shown on Savings / Withdrawals.
class SavingEntry extends Equatable {
  const SavingEntry({
    required this.id,
    required this.date,
    required this.amount,
  });

  final String id;
  final DateTime date;
  final int amount; // whole UGX amount

  @override
  List<Object?> get props => [id, date, amount];
}

/// Aggregated total and chronological ledger for either Savings or Withdrawals.
class SavingsLedger extends Equatable {
  const SavingsLedger({
    required this.totalAmount,
    required this.entries,
    this.unreadNotifications = 0,
  });

  final int totalAmount;
  final List<SavingEntry> entries;
  final int unreadNotifications;

  @override
  List<Object?> get props => [totalAmount, entries, unreadNotifications];
}
