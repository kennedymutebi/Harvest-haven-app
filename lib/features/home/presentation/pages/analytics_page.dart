import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/balance_bar_chart.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/monthly_savings_chart.dart';

/// Home Analytics screen matching Figma `Transaction Report#2.png`.
/// Lives inside Branch 0 (Home) so the bottom navigation bar remains visible.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({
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
      child: BlocConsumer<AnalyticsCubit, AnalyticsState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == ViewStatus.failure && state.analytics != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final analytics = state.analytics;
          final cubit = context.read<AnalyticsCubit>();

          if (analytics == null) {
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
                    child: PageHeader(title: 'Analytics', onBack: onBack),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: cubit.load,
                    ),
                  ),
                ],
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: 'Analytics',
                    onBack: onBack,
                    showAvatarBell: true,
                    unreadCount: analytics.unreadNotifications,
                    onBellTap: onBellTap,
                    onAvatarTap: onAvatarTap,
                  ),
                  const SizedBox(height: AppDimens.s20),
                  _TotalSavingMonthCard(
                    analytics: analytics,
                    selectedMonth: state.selectedMonth,
                    expanded: state.monthDropdownOpen,
                    onToggle: cubit.toggleMonthDropdown,
                    onSelectMonth: cubit.selectMonth,
                  ),
                  const SizedBox(height: AppDimens.s20),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimens.summaryPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Balance', style: AppText.paragraphSmallBold),
                        const SizedBox(height: AppDimens.s4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Money.ugx(analytics.balance),
                            style: AppText.display.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.s16),
                        BalanceBarChart(
                          points: analytics.balanceSeries,
                          selectedMonth: state.selectedMonth,
                          onMonthSelected: cubit.selectMonth,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.s20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimens.summaryPadding),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppDimens.radius),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFF5EE),
                          Color(0xFFEEFAF3),
                        ],
                      ),
                      boxShadow: AppDimens.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Monthly Savings',
                          style: AppText.paragraphLarge,
                        ),
                        const SizedBox(height: AppDimens.s16),
                        MonthlySavingsChart(points: analytics.monthlySavings),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TotalSavingMonthCard extends StatelessWidget {
  const _TotalSavingMonthCard({
    required this.analytics,
    required this.selectedMonth,
    required this.expanded,
    required this.onToggle,
    required this.onSelectMonth,
  });

  final HomeAnalytics analytics;
  final String selectedMonth;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    final months = analytics.balanceSeries.map((e) => e.month).toList();

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.cardPadding,
        vertical: AppDimens.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: const Key('analytics_month_selector'),
            borderRadius: BorderRadius.circular(AppDimens.s12),
            onTap: onToggle,
            child: Row(
              children: [
                const _DualToneBadge(),
                const SizedBox(width: AppDimens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total saving this month',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.paragraphMediumBold,
                      ),
                      const SizedBox(height: AppDimens.s4),
                      Text(
                        Money.ugx(analytics.totalSavingThisMonth),
                        style: AppText.paragraphSmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textHeading,
                ),
              ],
            ),
          ),
          if (expanded && months.isNotEmpty) ...[
            const SizedBox(height: AppDimens.s12),
            const Divider(),
            const SizedBox(height: AppDimens.s8),
            Wrap(
              spacing: AppDimens.s8,
              runSpacing: AppDimens.s8,
              children: [
                for (final month in months)
                  ChoiceChip(
                    label: Text(month),
                    selected:
                        month.toLowerCase() == selectedMonth.toLowerCase(),
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) => onSelectMonth(month),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Two-tone amber + green circular mark from `Transaction Report#2.png`.
class _DualToneBadge extends StatelessWidget {
  const _DualToneBadge();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: SizedBox(width: 24, height: 24),
            ),
          ),
          Positioned(
            left: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(4),
                  right: Radius.circular(12),
                ),
              ),
              child: SizedBox(width: 12, height: 22),
            ),
          ),
        ],
      ),
    );
  }
}
