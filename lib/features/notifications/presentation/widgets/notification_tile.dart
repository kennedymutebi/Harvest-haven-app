import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';

/// Category-coded notification card matching Figma `Message (2).png`.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
  });

  final AppNotification notification;
  final VoidCallback? onTap;

  (Color? solid, LinearGradient? gradient, IconData icon) _badgeStyle(
    NotificationCategory category,
  ) {
    return switch (category) {
      NotificationCategory.saving => (
          null,
          AppColors.primaryGradient,
          Icons.account_balance_rounded,
        ),
      NotificationCategory.finance => (
          AppColors.badge,
          null,
          Icons.person_rounded,
        ),
      NotificationCategory.alert => (
          const Color(0xFF0890FE),
          null,
          Icons.mark_chat_unread_rounded,
        ),
      NotificationCategory.account => (
          AppColors.warning,
          null,
          Icons.verified_user_rounded,
        ),
      NotificationCategory.withdraw => (
          const Color(0xFFE94E9B),
          null,
          Icons.local_atm_rounded,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (solidColor, gradient, icon) = _badgeStyle(notification.category);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        child: InkWell(
          key: Key('notification_tile_${notification.id}'),
          borderRadius: BorderRadius.circular(AppDimens.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.cardPadding),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: solidColor,
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: AppColors.onPrimary),
                ),
                const SizedBox(width: AppDimens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.h3.copyWith(
                                color: AppColors.textHeading,
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDimens.s8),
                          Text(
                            notification.dateLabel,
                            style: AppText.paragraphSmall
                                .copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.paragraphSmall
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                          if (!notification.isRead) ...[
                            const SizedBox(width: AppDimens.s8),
                            Container(
                              key: Key('notification_unread_${notification.id}'),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
