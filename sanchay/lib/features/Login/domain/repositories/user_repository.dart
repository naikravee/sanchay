import '../entities/user_entity.dart';

abstract interface class UserRepository {
  Future<UserEntity?> getCurrentUser();

  Future<void> createUser(UserEntity user);
}