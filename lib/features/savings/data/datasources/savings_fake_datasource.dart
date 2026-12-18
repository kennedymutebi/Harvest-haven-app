import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/savings/data/models/saving_entry_model.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Values mirror Figma `Group 12353.png` (Savings) and `Interest Rate.png`
/// (Withdrawals).
class SavingsFakeDataSource implements SavingsRemoteDataSource {
  SavingsFakeDataSource({this.delay = const Duration(milliseconds: 500)});
  final Duration delay;

  static final List<SavingEntryModel> _sampleEntries = [
    SavingEntryModel(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
    SavingEntryModel(id: '2', date: DateTime(2026, 10, 5), amount: 500000),
    SavingEntryModel(id: '3', date: DateTime(2026, 10, 6), amount: 500000),
    SavingEntryModel(id: '4', date: DateTime(2026, 10, 1), amount: 500000),
    SavingEntryModel(id: '5', date: DateTime(2026, 10, 1), amount: 500000),
    SavingEntryModel(id: '6', date: DateTime(2026, 10, 1), amount: 500000),
    SavingEntryModel(id: '7', date: DateTime(2026, 10, 1), amount: 500000),
    SavingEntryModel(id: '8', date: DateTime(2026, 10, 1), amount: 500000),
    SavingEntryModel(id: '9', date: DateTime(2026, 10, 1), amount: 500000),
  ];

  List<SavingEntryModel> _filter(DateTime? from, DateTime? to) {
    if (from == null && to == null) return _sampleEntries;
    return _sampleEntries.where((e) {
      if (from != null && e.date.isBefore(DateTime(from.year, from.month, from.day))) {
        return false;
      }
      if (to != null && e.date.isAfter(DateTime(to.year, to.month, to.day))) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Future<SavingsLedgerModel> getSavings({DateTime? from, DateTime? to}) async {
    await Future<void>.delayed(delay);
    final entries = _filter(from, to);
    final total = (from == null && to == null)
        ? 3200000
        : entries.fold<int>(0, (sum, e) => sum + e.amount);
    return SavingsLedgerModel(
      totalAmount: total,
      unreadNotifications: 3,
      entries: entries,
    );
  }

  @override
  Future<SavingsLedgerModel> getWithdrawals({DateTime? from, DateTime? to}) async {
    await Future<void>.delayed(delay);
    final entries = _filter(from, to);
    final total = (from == null && to == null)
        ? 20350000
        : entries.fold<int>(0, (sum, e) => sum + e.amount);
    return SavingsLedgerModel(
      totalAmount: total,
      unreadNotifications: 3,
      entries: entries,
    );
  }
}
