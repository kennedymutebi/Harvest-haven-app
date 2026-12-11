import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';

/// JSON model for a single [SavingEntry].
///
/// Expected item JSON shape once backend endpoints are defined:
/// `{ "id": "1", "date": "2026-10-04", "amount": 500000 }`
class SavingEntryModel extends SavingEntry {
  const SavingEntryModel({
    required super.id,
    required super.date,
    required super.amount,
  });

  factory SavingEntryModel.fromJson(Map<String, dynamic> json) {
    return SavingEntryModel(
      id: json['id'].toString(),
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toInt(),
    );
  }
}

/// JSON model for [SavingsLedger].
///
/// Expected response JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "total_amount": 3200000,
///   "unread_notifications": 3,
///   "entries": [
///     { "id": "1", "date": "2026-10-04", "amount": 500000 }
///   ]
/// }
/// ```
class SavingsLedgerModel extends SavingsLedger {
  const SavingsLedgerModel({
    required super.totalAmount,
    required super.entries,
    super.unreadNotifications = 0,
  });

  factory SavingsLedgerModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = (json['entries'] as List<dynamic>? ?? const []);
    return SavingsLedgerModel(
      totalAmount: (json['total_amount'] as num).toInt(),
      unreadNotifications:
          ((json['unread_notifications'] as num?) ?? 0).toInt(),
      entries: rawEntries
          .map((e) => SavingEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
