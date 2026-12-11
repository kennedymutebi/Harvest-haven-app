import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/widgets/history_tab_bar.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/widgets/month_summary_card.dart';

/// Payment History screen matching Figma `Payemt Jhistory.png`.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<TransactionsBloc, TransactionsState>(
        listenWhen: (prev, curr) => prev.historyStatus != curr.historyStatus,
        listener: (context, state) {
          if (state.historyStatus == ViewStatus.failure &&
              state.history != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<TransactionsBloc>();
          final items = state.history;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.s24,
                  AppDimens.s16,
                  AppDimens.s24,
                  AppDimens.s16,
                ),
                child: Column(
                  children: [
                    PageHeader(title: 'History', onBack: onBack),
                    const SizedBox(height: AppDimens.s20),
                    HistoryTabBar(
                      selected: state.selectedPeriod,
                      onChanged: (period) =>
                          bloc.add(HistoryRequested(period)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildBody(context, state, items, bloc),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TransactionsState state,
    List<dynamic>? items,
    TransactionsBloc bloc,
  ) {
    if (items == null) {
      if (state.historyStatus == ViewStatus.failure) {
        return ErrorView(
          message: state.message ?? 'Something went wrong',
          onRetry: () => bloc.add(HistoryRequested(state.selectedPeriod)),
        );
      }
      return const LoadingView();
    }

    final summaries = state.history!;

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(HistoryRequested(state.selectedPeriod));
        await bloc.stream.firstWhere(
          (s) => s.historyStatus != ViewStatus.loading,
        );
      },
      child: summaries.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 64),
                EmptyView(
                  icon: Icons.history_rounded,
                  message: 'No history records for this period.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.s24,
                AppDimens.s4,
                AppDimens.s24,
                AppDimens.s24,
              ),
              itemCount: summaries.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppDimens.s16),
              itemBuilder: (_, index) =>
                  MonthSummaryCard(summary: summaries[index]),
            ),
    );
  }
}
