import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';

/// JSON model for [Profile] (`GET` / `PATCH /api/mobile/profile/`).
class ProfileModel extends Profile {
  const ProfileModel({
    required super.customerId,
    required super.fullName,
    super.avatarId,
    super.language = 'English',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final avatarUrl = JsonParsers.parseNullableString(
      json['avatar_url'],
      emptyAsNull: true,
    );
    final avatarId = JsonParsers.parseNullableString(
      json['avatar_id'],
      emptyAsNull: true,
    );
    return ProfileModel(
      customerId: JsonParsers.parseString(json['customer_id']),
      fullName: JsonParsers.parseString(json['full_name']),
      avatarId: avatarUrl ?? avatarId,
      language:
          JsonParsers.parseNullableString(json['language'], emptyAsNull: true) ??
              'English',
    );
  }
}
