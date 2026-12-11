import 'package:equatable/equatable.dart';

/// Member profile details displayed on `SettingsPage` (`Setting #1.png`).
class Profile extends Equatable {
  const Profile({
    required this.customerId,
    required this.fullName,
    this.avatarId,
    this.language = 'English',
  });

  final String customerId; // e.g. "AMT0989"
  final String fullName; // e.g. "Mutebi Kennedy"
  final String? avatarId; // remote URL or local preset identifier
  final String language; // "English" or "Luganda"

  Profile copyWith({
    String? customerId,
    String? fullName,
    String? avatarId,
    bool clearAvatar = false,
    String? language,
  }) =>
      Profile(
        customerId: customerId ?? this.customerId,
        fullName: fullName ?? this.fullName,
        avatarId: clearAvatar ? null : (avatarId ?? this.avatarId),
        language: language ?? this.language,
      );

  @override
  List<Object?> get props => [customerId, fullName, avatarId, language];
}
