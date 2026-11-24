import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.username,
    required this.fullName,
  });

  final String id;
  final String username;
  final String fullName;

  @override
  List<Object?> get props => [id, username, fullName];
}