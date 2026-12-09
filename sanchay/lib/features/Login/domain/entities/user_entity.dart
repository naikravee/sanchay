class UserEntity {
  final String userId;
  final String username;
  final DateTime createdAt;

  const UserEntity({
    required this.userId,
    required this.username,
    required this.createdAt,
  });
}