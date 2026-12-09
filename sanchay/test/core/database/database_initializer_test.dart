
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:sanchay/core/database/app_database.dart';
import 'package:sanchay/core/database/database_initializer.dart';

void main() {
  late AppDatabase database;
  late DatabaseInitializer initializer;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    initializer = DatabaseInitializer(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('initializes default categories without creating duplicate entries',
      () async {
    await initializer.initialize();
    await initializer.initialize();

    final users = await database.select(database.users).get();
    final categories = await database.select(database.categories).get();

    expect(users, isEmpty);
    expect(categories.length, 8);
  });
}
