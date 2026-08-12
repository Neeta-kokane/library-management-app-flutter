import 'package:library_app/features/auth/data/models/user_model.dart';
import 'package:library_app/features/auth/domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({required super.token, required super.user});

  /// Maps directly onto the backend's `data` field for POST /auth/login:
  /// { "token": "...", "user": { "id", "name", "email" } }
  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      token: json['token'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
