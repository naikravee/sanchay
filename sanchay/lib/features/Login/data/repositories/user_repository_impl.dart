import 'dart:math';


import '../../../../core/database/app_database.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final AppDatabase database;

  UserRepositoryImpl(this.database);

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await database.select(database.users).getSingleOrNull();

    if (user == null) {
      return null;
    }

    return UserEntity(
      userId: user.userId,
      username: user.username,
      createdAt: DateTime.parse(user.createdAt),
    );
  }

  @override
  Future<void> createUser(UserEntity user) async {
    final random = Random.secure();

    final id = List.generate(
      16,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    await database.into(database.users).insert(
          UsersCompanion.insert(
            userId: 'usr_$id',
            username: user.username.trim(),
            createdAt: user.createdAt.toUtc().toIso8601String(),
          ),
        );
  }
}