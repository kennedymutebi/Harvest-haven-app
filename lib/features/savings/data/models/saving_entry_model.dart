import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';

/// JSON model for a single [SavingEntry].
///
/// Backend contract item shape:
/// `{ "id": "1", "date": "2026-10-04", "amount": 500000 }` (or `"500000.00"`).
class SavingEntryModel extends SavingEntry {
  const SavingEntryModel({
    required super.id,
    required super.date,
    required super.amount,
  });

  factory SavingEntryModel.fromJson(Map<String, dynamic> json) {
    return SavingEntryModel(
      id: JsonParsers.parseString(json['id']),
      date: JsonParsers.parseDateTime(json['date']),
      amount: JsonParsers.parseInt(json['amount']),
    );
  }
}

/// JSON model for [SavingsLedger] (`GET /api/mobile/savings/` and `/withdrawals/`).
class SavingsLedgerModel extends SavingsLedger {
  const SavingsLedgerModel({
    required super.totalAmount,
    required super.entries,
    super.unreadNotifications = 0,
  });

  factory SavingsLedgerModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = JsonParsers.extractMapList(json, const ['entries', 'results']);
    return SavingsLedgerModel(
      totalAmount: JsonParsers.parseInt(json['total_amount']),
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
      entries: rawEntries
          .map(SavingEntryModel.fromJson)
          .toList(growable: false),
    );
  }
}
