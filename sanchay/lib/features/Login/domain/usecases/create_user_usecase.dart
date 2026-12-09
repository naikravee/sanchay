import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class CreateUserUseCase {
  final UserRepository repository;

  CreateUserUseCase(this.repository);

  Future<void> call(String username) {
    final trimmedUsername = username.trim();

    if (trimmedUsername.isEmpty) {
      throw ArgumentError('Username cannot be empty.');
    }

    final user = UserEntity(
      userId: '',
      username: trimmedUsername,
      createdAt: DateTime.now().toUtc(),
    );

    return repository.createUser(user);
  }
}