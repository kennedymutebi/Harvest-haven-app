import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Circular profile avatar with bottom-right green metallic-gradient edit
/// pencil badge matching Figma `Setting #1.png`.
class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    required this.fullName,
    this.avatarId,
    this.isUpdating = false,
    required this.onEditTap,
  });

  final String fullName;
  final String? avatarId;
  final bool isUpdating;
  final VoidCallback onEditTap;

  /// Preset style palette for local avatar selection (avoids random images or
  /// extra native plugin dependencies until backend file upload is wired).
  static const presets = <(String id, String label, Color bg, Color fg)>[
    ('preset_green', 'Forest Green', AppColors.primaryLight, AppColors.primaryDeep),
    ('preset_teal', 'Sage Mint', Color(0xFFD6F0EA), Color(0xFF1B5440)),
    ('preset_lavender', 'Soft Lavender', Color(0xFFE4E3FF), Color(0xFF3629B7)),
    ('preset_amber', 'Warm Amber', Color(0xFFFFF0D6), Color(0xFFB36B00)),
  ];

  static bool isPhotoUrl(String? id) =>
      id != null && (id.startsWith('http://') || id.startsWith('https://'));

  static (Color bg, Color fg) styleFor(String? id) {
    for (final p in presets) {
      if (p.$1 == id) return (p.$3, p.$4);
    }
    return (AppColors.primaryLight, AppColors.primaryDeep);
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = styleFor(avatarId);
    final hasRemotePhoto = isPhotoUrl(avatarId);

    Widget buildFallback() => Text(
          _initials(fullName),
          style: AppText.display.copyWith(color: fg, fontSize: 30),
        );

    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: bg,
            child: isUpdating
                ? CircularProgressIndicator(strokeWidth: 2.5, color: fg)
                : hasRemotePhoto
                    ? ClipOval(
                        child: Image.network(
                          avatarId!,
                          key: const Key('profile_avatar_network_image'),
                          width: 104,
                          height: 104,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => buildFallback(),
                        ),
                      )
                    : buildFallback(),
          ),
          Positioned(
            right: 2,
            bottom: 4,
            child: Material(
              color: Colors.transparent,
              child: Ink(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: InkWell(
                  key: const Key('avatar_edit_button'),
                  customBorder: const CircleBorder(),
                  onTap: isUpdating ? null : onEditTap,
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
