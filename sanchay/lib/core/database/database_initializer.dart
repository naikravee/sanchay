
import 'package:drift/drift.dart';

import 'app_database.dart';

class DatabaseInitializer {
  final AppDatabase database;

  DatabaseInitializer(this.database);

  Future<void> initialize() async {
    await database.transaction(() async {
      await _seedDefaultCategories();
    });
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
