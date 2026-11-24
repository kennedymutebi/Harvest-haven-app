import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required this.token,
  });

  final String token;

  /// ASSUMED contract, adjust to the real API:
  /// { "token": "...", "user": { "id": "...", "username": "...", "full_name": "..." } }
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final u = (json['user'] as Map<String, dynamic>?) ?? json;
    return UserModel(
      id: u['id'].toString(),
      username: u['username'] as String,
      fullName: (u['full_name'] ?? u['username']) as String,
      token: json['token'] as String,
    );
  }

  @override
  List<Object?> get props => [...super.props, token];
}