import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/amount_text.dart';
import 'package:harvest_haven_mobile/core/widgets/date_range_filter_bar.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/widgets/savings_row.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/widgets/savings_summary_banner.dart';

/// Withdrawals screen matching Figma `Interest Rate.png`.
class WithdrawalsPage extends StatelessWidget {
  const WithdrawalsPage({
    super.key,
    this.onBack,
    this.onBellTap,
    this.onAvatarTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<SavingsBloc, SavingsState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == ViewStatus.failure && state.ledger != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final ledger = state.ledger;
          final bloc = context.read<SavingsBloc>();

          if (ledger == null) {
            if (state.status == ViewStatus.failure) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.s24,
                      AppDimens.s16,
                      AppDimens.s24,
                      AppDimens.s8,
                    ),
                    child: PageHeader(
                      title: 'Withdrawals',
                      titleColor: AppColors.danger,
                      onBack: onBack,
                    ),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: () => bloc.add(const WithdrawalsRequested()),
                    ),
                  ),
                ],
              );
            }
            return const LoadingView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              bloc.add(WithdrawalsRequested(
                from: state.fromDate,
                to: state.toDate,
              ));
              await bloc.stream.firstWhere(
                (s) => s.status != ViewStatus.loading,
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
                  title: 'Withdrawals',
                  titleColor: AppColors.danger,
                  onBack: onBack,
                  showAvatarBell: true,
                  stackAvatarBell: true,
                  unreadCount: ledger.unreadNotifications,
                  onBellTap: onBellTap,
                  onAvatarTap: onAvatarTap,
                ),
                const SizedBox(height: AppDimens.s20),
                SavingsSummaryBanner(
                  label: 'Total withdrawn',
                  totalAmount: ledger.totalAmount,
                  background: AppColors.danger,
                  icon: Icons.view_in_ar_outlined,
                ),
                const SizedBox(height: AppDimens.s16),
                DateRangeFilterBar(
                  fromDate: state.fromDate,
                  toDate: state.toDate,
                  onRangePicked: (range) => bloc.add(
                    WithdrawalsRequested(from: range.start, to: range.end),
                  ),
                  onReset: () => bloc.add(const WithdrawalsRequested()),
                ),
                const SizedBox(height: AppDimens.s16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Date of withdrawal',
                        style: AppText.paragraphMediumBold
                            .copyWith(color: AppColors.textMuted),
                      ),
                    ),
                    Text(
                      'Money',
                      style: AppText.paragraphMediumBold
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.s8),
                if (ledger.entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppDimens.s32),
                    child: EmptyView(
                      icon: Icons.outbox_rounded,
                      message: 'No withdrawals recorded yet.',
                    ),
                  )
                else
                  for (final entry in ledger.entries)
                    SavingsRow(entry: entry, tone: AmountTone.negative),
              ],
            ),
          );
        },
      ),
    );
  }
}
