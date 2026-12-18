import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required this.token,
    this.refreshToken,
    this.membershipId,
  });

  final String token;
  final String? refreshToken;
  final String? membershipId;

  /// Backend contract (`/api/mobile/auth/login/` & `/api/mobile/auth/register/`):
  /// ```json
  /// {
  ///   "token": "...",
  ///   "access": "...",
  ///   "refresh": "...",
  ///   "user": {
  ///     "id": "1",
  ///     "membership_id": "MEM001",
  ///     "username": "...",
  ///     "full_name": "...",
  ///     "role": "member"
  ///   }
  /// }
  /// ```
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final u = json['user'] is Map
        ? JsonParsers.asMap(json['user'])
        : json;
    final username = JsonParsers.parseString(u['username']);
    final fullName = JsonParsers.parseNullableString(
          u['full_name'],
          emptyAsNull: true,
        ) ??
        username;

    return UserModel(
      id: JsonParsers.parseString(u['id']),
      username: username,
      fullName: fullName,
      token: JsonParsers.parseString(json['token'] ?? json['access']),
      refreshToken: JsonParsers.parseNullableString(
        json['refresh'],
        emptyAsNull: true,
      ),
      membershipId: JsonParsers.parseNullableString(
        u['membership_id'],
        emptyAsNull: true,
      ),
    );
  }

  @override
  List<Object?> get props => [...super.props, token, refreshToken, membershipId];
}
