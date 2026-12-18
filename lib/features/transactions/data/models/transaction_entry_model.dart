import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';

/// JSON model for [TransactionEntry] (`GET /api/mobile/transactions/`).
class TransactionEntryModel extends TransactionEntry {
  const TransactionEntryModel({
    required super.id,
    required super.type,
    required super.title,
    required super.amount,
    required super.dateGroup,
    super.date,
    super.subtitle,
  });

  factory TransactionEntryModel.fromJson(Map<String, dynamic> json) {
    final rawType = JsonParsers.parseString(json['type']).toLowerCase();
    final type = rawType == 'withdrawal' || rawType == 'withdraw'
        ? TransactionType.withdrawal
        : TransactionType.deposit;
    final defaultTitle =
        type == TransactionType.withdrawal ? 'Withdraw' : 'Deposit';
    return TransactionEntryModel(
      id: JsonParsers.parseString(json['id']),
      type: type,
      title: JsonParsers.parseNullableString(json['title'], emptyAsNull: true) ??
          defaultTitle,
      amount: JsonParsers.parseInt(json['amount']),
      dateGroup:
          JsonParsers.parseNullableString(json['date_group'], emptyAsNull: true) ??
              'Recent',
      date: JsonParsers.parseNullableDateTime(json['date']),
      subtitle:
          JsonParsers.parseNullableString(json['subtitle'], emptyAsNull: true),
    );
  }
}

/// JSON model for [TransactionReport] (`GET /api/mobile/transactions/`).
class TransactionReportModel extends TransactionReport {
  const TransactionReportModel({
    required super.entries,
    super.unreadNotifications = 0,
  });

  factory TransactionReportModel.fromJson(Map<String, dynamic> json) {
    final rawEntries =
        JsonParsers.extractMapList(json, const ['entries', 'results']);
    return TransactionReportModel(
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
      entries: rawEntries
          .map(TransactionEntryModel.fromJson)
          .toList(growable: false),
    );
  }
}
