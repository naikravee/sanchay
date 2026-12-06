
import 'dart:math';

import 'package:drift/drift.dart';

import 'app_database.dart';

class DatabaseInitializer {
  final AppDatabase database;

  DatabaseInitializer(this.database);

  Future<void> initialize() async {
    await database.transaction(() async {
      final existingUser = await database
          .select(database.users)
          .getSingleOrNull();

      if (existingUser == null) {
        await _createLocalUser();
      }

      await _seedDefaultCategories();
    });
  }

  Future<void> _createLocalUser() async {
    final random = Random.secure();

    final id = List.generate(
      16,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    await database.into(database.users).insert(
      UsersCompanion.insert(
        userId: 'usr_$id',
        username: 'Sanchay User',
        createdAt: _currentTimestamp(),
      ),
    );
  }

  Future<void> _seedDefaultCategories() async {
    const categoryNames = [
      'Food',
      'Travel',
      'Shopping',
      'Bills',
      'Entertainment',
      'Health',
      'Education',
      'Other',
    ];

    final timestamp = _currentTimestamp();

    await database.batch((batch) {
      batch.insertAll(
        database.categories,
        [
          for (final name in categoryNames)
            CategoriesCompanion.insert(
              categoryId: 'cat_${name.toLowerCase()}',
              name: name,
              isSystem: const Value(true),
              createdAt: timestamp,
              updatedAt: timestamp,
            ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  String _currentTimestamp() {
    return '${DateTime.now().toUtc().toIso8601String().split('.').first}Z';
  }
}
