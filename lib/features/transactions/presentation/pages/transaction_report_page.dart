import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/date_range_filter_bar.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/widgets/transaction_tile.dart';

/// Transaction Report screen matching Figma `Transaction Report (2).png`.
class TransactionReportPage extends StatelessWidget {
  const TransactionReportPage({
    super.key,
    this.onBack,
    this.onViewHistory,
    this.onBellTap,
    this.onAvatarTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onViewHistory;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<TransactionsBloc, TransactionsState>(
        listenWhen: (prev, curr) => prev.reportStatus != curr.reportStatus,
        listener: (context, state) {
          if (state.reportStatus == ViewStatus.failure &&
              state.report != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final report = state.report;
          final bloc = context.read<TransactionsBloc>();

          if (report == null) {
            if (state.reportStatus == ViewStatus.failure) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.s24,
                      AppDimens.s16,
                      AppDimens.s24,
                      AppDimens.s8,
                    ),
                    child:
                        PageHeader(title: 'Transaction report', onBack: onBack),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: () => bloc.add(const TransactionsRequested()),
                    ),
                  ),
                ],
              );
            }
            return const LoadingView();
          }

          final grouped = _groupEntries(report.entries);

          return RefreshIndicator(
            onRefresh: () async {
              bloc.add(TransactionsRequested(
                from: state.fromDate,
                to: state.toDate,
              ));
              await bloc.stream.firstWhere(
                (s) => s.reportStatus != ViewStatus.loading,
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.s24,
                AppDimens.s16,
                AppDimens.s24,
                AppDimens.s24,
              ),
              children: [
                PageHeader(
                  title: 'Transaction report',
                  onBack: onBack,
                  showAvatarBell: true,
                  stackAvatarBell: true,
                  unreadCount: report.unreadNotifications,
                  onBellTap: onBellTap,
                  onAvatarTap: onAvatarTap,
                  trailing: onViewHistory == null
                      ? null
                      : AppTextLink(
                          'History',
                          onPressed: onViewHistory,
                          style: AppText.paragraphSmallBold
                              .copyWith(color: AppColors.primaryDeep),
                        ),
                ),
                const SizedBox(height: AppDimens.s16),
                DateRangeFilterBar(
                  fromDate: state.fromDate,
                  toDate: state.toDate,
                  onRangePicked: (range) => bloc.add(
                    TransactionsRequested(from: range.start, to: range.end),
                  ),
                  onReset: () => bloc.add(const TransactionsRequested()),
                ),
                const SizedBox(height: AppDimens.s16),
                if (report.entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppDimens.s32),
                    child: EmptyView(
                      icon: Icons.receipt_long_outlined,
                      message: 'No transactions recorded yet.',
                    ),
                  )
                else
                  for (final group in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppDimens.s12,
                        bottom: AppDimens.s4,
                      ),
                      child: Text(
                        group.key,
                        style: AppText.paragraphSmallBold
                            .copyWith(color: AppColors.textMuted),
                      ),
                    ),
                    for (final entry in group.value)
                      TransactionTile(entry: entry),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  Map<String, List<TransactionEntry>> _groupEntries(
    List<TransactionEntry> entries,
  ) {
    final map = <String, List<TransactionEntry>>{};
    for (final entry in entries) {
      map.putIfAbsent(entry.dateGroup, () => <TransactionEntry>[]).add(entry);
    }
    return map;
  }
}
