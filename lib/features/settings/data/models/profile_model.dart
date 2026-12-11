import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';

/// JSON model for [Profile].
///
/// Expected JSON shape once the Django REST API profile endpoint is defined:
/// ```json
/// {
///   "customer_id": "AMT0989",
///   "full_name": "Mutebi Kennedy",
///   "avatar_url": null,
///   "language": "English"
/// }
/// ```
class ProfileModel extends Profile {
  const ProfileModel({
    required super.customerId,
    required super.fullName,
    super.avatarId,
    super.language = 'English',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      customerId: json['customer_id'].toString(),
      fullName: json['full_name'] as String,
      avatarId: (json['avatar_url'] ?? json['avatar_id']) as String?,
      language: (json['language'] as String?) ?? 'English',
    );
  }
}
