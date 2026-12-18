import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/month_summary_model.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/transaction_entry_model.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Values mirror Figma `Transaction Report (2).png` and `Payemt Jhistory.png`.
class TransactionsFakeDataSource implements TransactionsRemoteDataSource {
  TransactionsFakeDataSource({this.delay = const Duration(milliseconds: 500)});
  final Duration delay;

  @override
  Future<TransactionReportModel> getTransactions({
    DateTime? from,
    DateTime? to,
  }) async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE DATA matching Transaction Report (2).png.
    return const TransactionReportModel(
      unreadNotifications: 3,
      entries: [
        TransactionEntryModel(
          id: '1',
          type: TransactionType.withdrawal,
          title: 'Withdraw',
          subtitle: 'Successfully',
          amount: 3000280,
          dateGroup: 'Today',
        ),
        TransactionEntryModel(
          id: '2',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '3',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '4',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '5',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '6',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '7',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
        TransactionEntryModel(
          id: '8',
          type: TransactionType.deposit,
          title: 'Deposit',
          amount: 2001200,
          dateGroup: 'Yesterday',
        ),
      ],
    );
  }

  @override
  Future<List<MonthSummaryModel>> getHistory(HistoryPeriod period) async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE DATA matching Payemt Jhistory.png.
    return switch (period) {
      HistoryPeriod.daily => const [
          MonthSummaryModel(
            id: 'daily-1',
            periodLabel: 'Today',
            asOfDate: '30/11/2026',
            totalCollected: 50000,
            totalWithdrawn: 10000,
            charges: 500,
            closingBalance: 39500,
          ),
          MonthSummaryModel(
            id: 'daily-2',
            periodLabel: 'Yesterday',
            asOfDate: '29/11/2026',
            totalCollected: 75000,
            totalWithdrawn: 0,
            charges: 500,
            closingBalance: 74500,
          ),
        ],
      HistoryPeriod.monthly => const [
          MonthSummaryModel(
            id: 'oct-2026',
            periodLabel: 'October',
            asOfDate: '30/11/2026',
            totalCollected: 500000,
            totalWithdrawn: 20000,
            charges: 3000,
            closingBalance: 487000,
          ),
          MonthSummaryModel(
            id: 'aug-2026',
            periodLabel: 'August',
            totalCollected: 500000,
            totalWithdrawn: 20000,
            charges: 3000,
            closingBalance: 487000,
          ),
          MonthSummaryModel(
            id: 'jul-2026',
            periodLabel: 'July',
            totalCollected: 420000,
            totalWithdrawn: 15000,
            charges: 2500,
            closingBalance: 402500,
            initiallyExpanded: false,
          ),
        ],
      HistoryPeriod.annual => const [
          MonthSummaryModel(
            id: '2026',
            periodLabel: '2026',
            asOfDate: '30/11/2026',
            totalCollected: 5600000,
            totalWithdrawn: 400000,
            charges: 36000,
            closingBalance: 5164000,
          ),
          MonthSummaryModel(
            id: '2025',
            periodLabel: '2025',
            totalCollected: 4100000,
            totalWithdrawn: 350000,
            charges: 28000,
            closingBalance: 3722000,
            initiallyExpanded: false,
          ),
        ],
    };
  }
}
