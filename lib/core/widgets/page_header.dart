import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/avatar_bell_header.dart';

/// Standard white-surface screen header matching the Figma interior screens.
///
/// Supports an optional back button, title with optional custom color (e.g.
/// danger red for Withdrawals), and an optional [AvatarBellHeader] either
/// placed inline on the right or stacked above the title row.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.titleColor,
    this.showBack = true,
    this.onBack,
    this.showAvatarBell = false,
    this.stackAvatarBell = false,
    this.unreadCount = 0,
    this.avatar,
    this.onBellTap,
    this.onAvatarTap,
    this.trailing,
  });

  final String title;
  final Color? titleColor;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showAvatarBell;
  final bool stackAvatarBell;
  final int unreadCount;
  final ImageProvider? avatar;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bellWidget = showAvatarBell
        ? AvatarBellHeader(
            unreadCount: unreadCount,
            avatar: avatar,
            onBellTap: onBellTap,
            onAvatarTap: onAvatarTap,
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bellWidget != null && stackAvatarBell) ...[
          Align(alignment: Alignment.centerRight, child: bellWidget),
          const SizedBox(height: AppDimens.s12),
        ],
        Row(
          children: [
            if (showBack) ...[
              InkResponse(
                key: const Key('page_header_back'),
                radius: 22,
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                child: const Padding(
                  padding: EdgeInsets.only(right: AppDimens.s8),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 28,
                    color: AppColors.textHeading,
                  ),
                ),
              ),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.h2.copyWith(
                  color: titleColor ?? AppColors.textHeading,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppDimens.s12),
              trailing!,
            ] else if (bellWidget != null && !stackAvatarBell) ...[
              const SizedBox(width: AppDimens.s12),
              bellWidget,
            ],
          ],
        ),
      ],
    );
  }
}
