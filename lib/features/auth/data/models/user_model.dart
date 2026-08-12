import 'package:library_app/features/auth/domain/entities/user_entity.dart';

/// Data-layer model. Knows about JSON; the entity it extends does not.
/// This is the standard Clean Architecture trick for avoiding a separate
/// mapper class — the model IS-A entity, plus serialization.
class UserModel extends UserEntity {
  const UserModel({required super.id, required super.name, required super.email});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}
