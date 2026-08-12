/// Pure domain entity. No `fromJson`, no Flutter imports — the Domain
/// layer must never know how data is transported or persisted.
class UserEntity {
  final int id;
  final String name;
  final String email;

  const UserEntity({required this.id, required this.name, required this.email});
}
