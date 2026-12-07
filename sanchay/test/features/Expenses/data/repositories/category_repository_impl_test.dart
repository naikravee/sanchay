
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:sanchay/core/database/app_database.dart';
import 'package:sanchay/features/Expenses/data/repositories/category_repository_impl.dart';
import 'package:sanchay/features/Expenses/domain/entities/category_entity.dart';

void main() {
  late AppDatabase database;
  late CategoryRepositoryImpl repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = CategoryRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  CategoryEntity createCategory({
    String id = 'cat_custom_1',
    String name = 'Personal Care',
  }) {
    return CategoryEntity(
      categoryId: id,
      name: name,
      description: 'Custom category',
      isSystem: false,
    );
  }

  test('adds and retrieves a custom category', () async {
    final category = createCategory();

    await repository.addCategory(category);

    final result = await repository.getCategories();

    expect(result.length, 1);
    expect(result.first.categoryId, category.categoryId);
    expect(result.first.name, category.name);
    expect(result.first.isSystem, false);
  });

  test('updates an existing custom category', () async {
    await repository.addCategory(createCategory());

    final updatedCategory = createCategory(
      name: 'Personal Expenses',
    );

    await repository.updateCategory(updatedCategory);

    final result = await repository.getCategories();

    expect(result.length, 1);
    expect(result.first.name, 'Personal Expenses');
  });

  test('soft deletes a custom category', () async {
    await repository.addCategory(createCategory());

    await repository.deleteCategory('cat_custom_1');

    final result = await repository.getCategories();

    expect(result, isEmpty);

    final storedCategory = await (database.select(database.categories)
          ..where((table) =>
              table.categoryId.equals('cat_custom_1')))
        .getSingle();

    expect(storedCategory.deletedAt, isNotNull);
  });

  test('does not return soft-deleted categories', () async {
    await repository.addCategory(createCategory());

    await repository.deleteCategory('cat_custom_1');

    final result = await repository.getCategories();

    expect(result, isEmpty);
  });

  test('prevents updating system categories', () async {
    await database.into(database.categories).insert(
      CategoriesCompanion.insert(
        categoryId: 'cat_food',
        name: 'Food',
        isSystem: const Value(true),
        createdAt: '2026-12-06T10:00:00Z',
        updatedAt: '2026-12-06T10:00:00Z',
      ),
    );

    await expectLater(
      repository.updateCategory(
        CategoryEntity(
          categoryId: 'cat_food',
          name: 'Modified Food',
          isSystem: true,
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('prevents deleting system categories', () async {
    await database.into(database.categories).insert(
      CategoriesCompanion.insert(
        categoryId: 'cat_food',
        name: 'Food',
        isSystem: const Value(true),
        createdAt: '2026-12-06T10:00:00Z',
        updatedAt: '2026-12-06T10:00:00Z',
      ),
    );

    await expectLater(
      repository.deleteCategory('cat_food'),
      throwsA(isA<StateError>()),
    );
  });
}
