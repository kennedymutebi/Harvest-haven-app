import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/live_status_badge.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/widgets/profile_avatar_picker.dart';

/// Notification bell with unread badge + profile avatar (top right).
///
/// Automatically listens to the shared [UnreadCountCubit] and
/// [ProfileAvatarCubit] when present in the widget tree so every screen stays
/// in sync as notifications arrive/are read or the member updates their photo.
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
    UnreadCountCubit? unreadCubit;
    try {
      unreadCubit = BlocProvider.of<UnreadCountCubit>(context, listen: false);
    } catch (_) {
      unreadCubit = null;
    }

    ProfileAvatarCubit? avatarCubit;
    try {
      avatarCubit = BlocProvider.of<ProfileAvatarCubit>(context, listen: false);
    } catch (_) {
      avatarCubit = null;
    }

    Widget buildWithCount(int displayCount) {
      if (avatarCubit == null) {
        return _buildRow(displayCount, null);
      }
      return BlocBuilder<ProfileAvatarCubit, ProfileAvatarState>(
        bloc: avatarCubit,
        builder: (_, avatarState) => _buildRow(displayCount, avatarState),
      );
    }

    if (unreadCubit == null) {
      return buildWithCount(unreadCount);
    }

    return BlocBuilder<UnreadCountCubit, int?>(
      bloc: unreadCubit,
      builder: (_, sharedCount) => buildWithCount(sharedCount ?? unreadCount),
    );
  }

  Widget _buildAvatarWidget(ProfileAvatarState? avatarState) {
    if (avatar != null) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.primaryLight,
        backgroundImage: avatar,
      );
    }
    final avatarId = avatarState?.avatarId;
    final (bg, fg) = ProfileAvatarPicker.styleFor(avatarId);
    if (ProfileAvatarPicker.isPhotoUrl(avatarId)) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: bg,
        child: ClipOval(
          child: Image.network(
            avatarId!,
            key: const Key('header_avatar_network_image'),
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(Icons.person, color: fg),
          ),
        ),
      );
    }
    return CircleAvatar(
      radius: 20,
      backgroundColor: bg,
      child: Icon(Icons.person, color: fg),
    );
  }

  Widget _buildRow(int displayCount, ProfileAvatarState? avatarState) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LiveStatusBadge(),
        GestureDetector(
          onTap: onBellTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded,
                  size: 28, color: AppColors.textPrimary),
              if (displayCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: AppColors.badge,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.all(Radius.circular(8))),
                    child: Text(
                      displayCount > 9 ? '9+' : '$displayCount',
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
          child: _buildAvatarWidget(avatarState),
        ),
      ],
    );
  }
}
