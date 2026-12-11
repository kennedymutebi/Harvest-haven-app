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

  @override
  Future<SavingsLedgerModel> getSavings() async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE DATA matching Group 12353.png.
    return SavingsLedgerModel(
      totalAmount: 3200000,
      unreadNotifications: 3,
      entries: _sampleEntries,
    );
  }

  @override
  Future<SavingsLedgerModel> getWithdrawals() async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE DATA matching Interest Rate.png.
    return SavingsLedgerModel(
      totalAmount: 20350000,
      unreadNotifications: 3,
      entries: _sampleEntries,
    );
  }
}
