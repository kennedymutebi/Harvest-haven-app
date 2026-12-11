import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/date_utils.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/avatar_bell_header.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/status_chip.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/balance_card.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/money_activity_card.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/performance_card.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/view_buttons_row.dart';

/// Needs a HomeCubit above it and a Scaffold (provided by the router shell).
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onViewReport,
    required this.onViewSavings,
    required this.onViewWithdrawals,
    this.onViewAnalytics,
    this.onBellTap,
    this.onAvatarTap,
    this.now,
  });

  final VoidCallback onViewReport;
  final VoidCallback onViewSavings;
  final VoidCallback onViewWithdrawals;
  final VoidCallback? onViewAnalytics;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  /// Lets tests fix the time of day. Defaults to DateTime.now.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          // A refresh failed but old numbers are still on screen.
          if (state.status == ViewStatus.failure && state.summary != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final summary = state.summary;
          final cubit = context.read<HomeCubit>();

          if (summary == null) {
            if (state.status == ViewStatus.failure) {
              return ErrorView(
                message: state.message ?? 'Something went wrong',
                onRetry: cubit.load,
              );
            }
            return const LoadingView();
          }

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.s24,
                AppDimens.s16,
                AppDimens.s24,
                AppDimens.s24,
              ),
              child: _Content(
                summary: summary,
                greeting: AppDates.greeting((now ?? DateTime.now)()),
                onViewReport: onViewReport,
                onViewSavings: onViewSavings,
                onViewWithdrawals: onViewWithdrawals,
                onViewAnalytics: onViewAnalytics,
                onBellTap: onBellTap,
                onAvatarTap: onAvatarTap,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.summary,
    required this.greeting,
    required this.onViewReport,
    required this.onViewSavings,
    required this.onViewWithdrawals,
    this.onViewAnalytics,
    this.onBellTap,
    this.onAvatarTap,
  });

  final DashboardSummary summary;
  final String greeting;
  final VoidCallback onViewReport;
  final VoidCallback onViewSavings;
  final VoidCallback onViewWithdrawals;
  final VoidCallback? onViewAnalytics;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: AvatarBellHeader(
            unreadCount: summary.unreadNotifications,
            onBellTap: onBellTap,
            onAvatarTap: onAvatarTap,
          ),
        ),
        const SizedBox(height: AppDimens.s8),
        Text(
          '$greeting,\n${summary.displayName}!',
          style: AppText.display.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        const SizedBox(height: AppDimens.s20),
        BalanceCard(
          summary: summary,
          onViewReport: onViewReport,
          onViewAnalytics: onViewAnalytics,
        ),
        const SizedBox(height: AppDimens.s20),
        const Row(
          children: [
            Expanded(
              child: Text('Performance', style: AppText.paragraphMediumBold),
            ),
            SizedBox(width: AppDimens.s12),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusChip('Today', background: AppColors.danger),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.s12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PerformanceCard(
                  progress: summary.targetProgress,
                  targetName: summary.targetName,
                ),
              ),
              const SizedBox(width: AppDimens.s12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MoneyActivityCard(
                      key: const Key('money_received'),
                      label: 'Money received',
                      amount: summary.receivedToday,
                      icon: Icons.view_in_ar_rounded,
                      background: AppColors.primaryDeep,
                    ),
                    const SizedBox(height: AppDimens.s12),
                    MoneyActivityCard(
                      key: const Key('money_withdrawn'),
                      label: 'Money withdrawn',
                      amount: summary.withdrawnToday,
                      icon: Icons.view_in_ar_outlined,
                      background: AppColors.danger,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.s20),
        ViewButtonsRow(
          onViewSavings: onViewSavings,
          onViewWithdrawals: onViewWithdrawals,
        ),
      ],
    );
  }
}
