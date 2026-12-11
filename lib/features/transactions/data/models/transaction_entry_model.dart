import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';

/// JSON model for [TransactionEntry].
///
/// Expected item JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "id": "1",
///   "type": "withdrawal",
///   "title": "Withdraw",
///   "subtitle": "Successfully",
///   "amount": 3000280,
///   "date_group": "Today"
/// }
/// ```
class TransactionEntryModel extends TransactionEntry {
  const TransactionEntryModel({
    required super.id,
    required super.type,
    required super.title,
    required super.amount,
    required super.dateGroup,
    super.subtitle,
  });

  factory TransactionEntryModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] as String? ?? '').toLowerCase();
    final type = rawType == 'withdrawal' || rawType == 'withdraw'
        ? TransactionType.withdrawal
        : TransactionType.deposit;
    return TransactionEntryModel(
      id: json['id'].toString(),
      type: type,
      title: (json['title'] as String?) ??
          (type == TransactionType.withdrawal ? 'Withdraw' : 'Deposit'),
      amount: (json['amount'] as num).toInt(),
      dateGroup: (json['date_group'] as String?) ?? 'Recent',
      subtitle: json['subtitle'] as String?,
    );
  }
}

/// JSON model for [TransactionReport].
///
/// Expected response JSON shape:
/// ```json
/// {
///   "unread_notifications": 3,
///   "entries": [ ... ]
/// }
/// ```
class TransactionReportModel extends TransactionReport {
  const TransactionReportModel({
    required super.entries,
    super.unreadNotifications = 0,
  });

  factory TransactionReportModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = (json['entries'] as List<dynamic>? ?? const []);
    return TransactionReportModel(
      unreadNotifications:
          ((json['unread_notifications'] as num?) ?? 0).toInt(),
      entries: rawEntries
          .map(
            (e) => TransactionEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }
}
