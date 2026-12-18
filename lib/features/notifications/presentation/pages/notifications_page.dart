import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/widgets/notification_tile.dart';

/// Notifications list screen matching Figma `Message (2).png`.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    this.onBack,
    this.onNotificationTap,
  });

  final VoidCallback? onBack;

  /// Invoked when the user taps a notification so the router can navigate to
  /// the relevant screen (e.g. Savings, Withdrawals, Transactions, Settings).
  final ValueChanged<AppNotification>? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<NotificationsBloc, NotificationsState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == ViewStatus.failure && state.items != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Could not refresh')),
            );
          }
        },
        builder: (context, state) {
          final items = state.items;
          final bloc = context.read<NotificationsBloc>();

          if (items == null) {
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
                    child: PageHeader(title: 'Notifications', onBack: onBack),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: () => bloc.add(const NotificationsRequested()),
                    ),
                  ),
                ],
              );
            }
            return const LoadingView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              bloc.add(const NotificationsRequested());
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
                  title: 'Notifications',
                  onBack: onBack,
                  trailing: state.unreadCount > 0
                      ? TextButton(
                          key: const Key('notifications_mark_all_read'),
                          onPressed: () =>
                              bloc.add(const AllNotificationsReadMarked()),
                          child: const Text('Mark all read'),
                        )
                      : null,
                ),
                const SizedBox(height: AppDimens.s20),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppDimens.s32),
                    child: EmptyView(
                      icon: Icons.notifications_none_rounded,
                      message: 'You are all caught up.',
                    ),
                  )
                else
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppDimens.s16),
                    NotificationTile(
                      notification: items[i],
                      onTap: () => _handleTap(context, bloc, items[i]),
                    ),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleTap(
    BuildContext context,
    NotificationsBloc bloc,
    AppNotification item,
  ) {
    bloc.add(NotificationReadMarked(item.id));
    final isSupportReply = item.category == NotificationCategory.alert &&
        item.title.toLowerCase().contains('reply');
    if (onNotificationTap != null &&
        (item.category != NotificationCategory.alert || isSupportReply)) {
      onNotificationTap!(item);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: AppText.h2),
              const SizedBox(height: AppDimens.s8),
              Text(item.body, style: AppText.paragraphMedium),
            ],
          ),
        ),
      ),
    );
  }
}
