import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Notification bell with unread badge + profile avatar (top right).
class AvatarBellHeader extends StatelessWidget {
  const AvatarBellHeader({
    super.key,
    this.unreadCount = 0,
    this.avatar,
    this.onBellTap,
    this.onAvatarTap,
  });

  final int unreadCount;
  final ImageProvider? avatar;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onBellTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  size: 28, color: AppColors.textPrimary),
              if (unreadCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: AppColors.badge, shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.all(Radius.circular(8))),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: AppText.badge,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.s16),
        GestureDetector(
          onTap: onAvatarTap,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: avatar,
            child: avatar == null
                ? const Icon(Icons.person, color: AppColors.primaryDeep)
                : null,
          ),
        ),
      ],
    );
  }
}