import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/consolidated_progress_card.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/target_card.dart';

/// Savings Targets overview screen matching Figma `Transaction Report (1).png`.
class TargetsPage extends StatelessWidget {
  const TargetsPage({
    super.key,
    required this.onNewTarget,
    this.onEditTarget,
    this.onBellTap,
    this.onAvatarTap,
    this.now,
  });

  final VoidCallback onNewTarget;
  final ValueChanged<SavingsTarget>? onEditTarget;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<TargetsBloc, TargetsState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.submitStatus != curr.submitStatus ||
            prev.lastAction != curr.lastAction,
        listener: (context, state) {
          if (state.status == ViewStatus.failure && state.overview != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          } else if (state.submitStatus == ViewStatus.failure &&
              ModalRoute.of(context)?.isCurrent != false) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not update target')),
            );
            context.read<TargetsBloc>().add(const TargetSubmissionCleared());
          } else if (state.submitStatus == ViewStatus.success &&
              state.lastAction == TargetSubmissionAction.deleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Target deleted')),
            );
            context.read<TargetsBloc>().add(const TargetSubmissionCleared());
          }
        },
        builder: (context, state) {
          final overview = state.overview;
          final bloc = context.read<TargetsBloc>();

          if (overview == null) {
            if (state.status == ViewStatus.failure) {
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppDimens.s24,
                      AppDimens.s16,
                      AppDimens.s24,
                      AppDimens.s8,
                    ),
                    child: PageHeader(title: 'Savings Targets', showBack: false),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: () => bloc.add(const TargetsRequested()),
                    ),
                  ),
                ],
              );
            }
            return const LoadingView();
          }

          final allCount = overview.targets.length;
          final completedCount =
              overview.targets.where((t) => t.isCompleted).length;
          final inProgressCount = allCount - completedCount;
          final visible = state.filteredTargets;

          return RefreshIndicator(
            onRefresh: () async {
              bloc.add(const TargetsRequested());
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
                  title: 'Savings Targets',
                  showBack: false,
                  showAvatarBell: true,
                  unreadCount: overview.unreadNotifications,
                  onBellTap: onBellTap,
                  onAvatarTap: onAvatarTap,
                ),
                const SizedBox(height: AppDimens.s20),
                ConsolidatedProgressCard(
                  overview: overview,
                  onNewTarget: onNewTarget,
                ),
                const SizedBox(height: AppDimens.s20),
                _FilterBar(
                  selected: state.filter,
                  allCount: allCount,
                  inProgressCount: inProgressCount,
                  completedCount: completedCount,
                  onFilter: (f) => bloc.add(TargetFilterChanged(f)),
                  onSortTap: () => bloc.add(const TargetSortCycled()),
                ),
                const SizedBox(height: AppDimens.s16),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppDimens.s32),
                    child: EmptyView(
                      icon: Icons.add_task_rounded,
                      message: 'No savings targets match this filter.',
                    ),
                  )
                else
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppDimens.s16),
                    TargetCard(
                      target: visible[i],
                      now: now,
                      onEditTap: () => _handleEdit(context, visible[i]),
                      onDeleteTap: () => _confirmDelete(context, visible[i]),
                      onMoreTap: () => _showTargetDetails(context, visible[i]),
                    ),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleEdit(BuildContext context, SavingsTarget target) {
    onEditTarget?.call(target);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SavingsTarget target,
  ) async {
    final bloc = context.read<TargetsBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Target'),
        content: Text(
          'Delete "${target.name}"? Your SACCO savings balance will not be affected.',
        ),
        actions: [
          TextButton(
            key: const Key('confirm_delete_cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm_delete_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(TargetDeletedRequested(target.id));
    }
  }

  void _showTargetDetails(BuildContext context, SavingsTarget target) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(target.name, style: AppText.h2),
              const SizedBox(height: AppDimens.s8),
              Text(
                'Progress: ${target.progressPercent}%'
                '${target.isPriority ? ' • Top Goal' : ''}',
                style: AppText.paragraphMedium,
              ),
              const SizedBox(height: AppDimens.s16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primaryDeep,
                ),
                title: const Text('Edit Target'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _handleEdit(context, target);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: Text(
                  'Delete Target',
                  style: AppText.paragraphMedium.copyWith(
                    color: AppColors.danger,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _confirmDelete(context, target);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.allCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.onFilter,
    required this.onSortTap,
  });

  final TargetFilter selected;
  final int allCount;
  final int inProgressCount;
  final int completedCount;
  final ValueChanged<TargetFilter> onFilter;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(
                  label: 'All ($allCount)',
                  selected: selected == TargetFilter.all,
                  onTap: () => onFilter(TargetFilter.all),
                ),
                const SizedBox(width: AppDimens.s8),
                _FilterPill(
                  label: 'In Progress ($inProgressCount)',
                  selected: selected == TargetFilter.inProgress,
                  onTap: () => onFilter(TargetFilter.inProgress),
                ),
                const SizedBox(width: AppDimens.s8),
                _FilterPill(
                  label: 'Completed ($completedCount)',
                  selected: selected == TargetFilter.completed,
                  onTap: () => onFilter(TargetFilter.completed),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimens.s8),
        Material(
          color: const Color(0xFFF0F1F5),
          shape: const CircleBorder(),
          child: InkWell(
            key: const Key('targets_sort_button'),
            customBorder: const CircleBorder(),
            onTap: onSortTap,
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                Icons.sort_rounded,
                size: 18,
                color: AppColors.textHeading,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : const Color(0xFFF0F1F5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: AppText.paragraphSmallBold.copyWith(
            color: selected ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
