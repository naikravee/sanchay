
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final AppDatabase database;

  CategoryRepositoryImpl(this.database);

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final rows = await (database.select(database.categories)
          ..where((table) => table.deletedAt.isNull())
          ..orderBy([(table) => OrderingTerm.asc(table.name)]))
        .get();

    return rows.map(_toEntity).toList();
  }

  @override
  Future<void> addCategory(CategoryEntity category) async {
    final timestamp = _currentTimestamp();

    await database.into(database.categories).insert(
      CategoriesCompanion.insert(
        categoryId: category.categoryId,
        name: category.name,
        description: Value(category.description),
        isSystem: const Value(false),
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    final existing = await _getCategory(category.categoryId);

    if (existing == null || existing.isSystem) {
      throw StateError('Category cannot be updated.');
    }

    await (database.update(database.categories)
          ..where((table) =>
              table.categoryId.equals(category.categoryId) &
              table.deletedAt.isNull()))
        .write(
      CategoriesCompanion(
        name: Value(category.name),
        description: Value(category.description),
        updatedAt: Value(_currentTimestamp()),
      ),
    );
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final existing = await _getCategory(categoryId);

    if (existing == null || existing.isSystem) {
      throw StateError('Category cannot be deleted.');
    }

    final timestamp = _currentTimestamp();

    await (database.update(database.categories)
          ..where((table) =>
              table.categoryId.equals(categoryId) &
              table.deletedAt.isNull()))
        .write(
      CategoriesCompanion(
        deletedAt: Value(timestamp),
        updatedAt: Value(timestamp),
      ),
    );
  }

  Future<Category?> _getCategory(String categoryId) {
    return (database.select(database.categories)
          ..where((table) =>
              table.categoryId.equals(categoryId) &
              table.deletedAt.isNull()))
        .getSingleOrNull();
  }

  CategoryEntity _toEntity(Category category) {
    return CategoryEntity(
      categoryId: category.categoryId,
      name: category.name,
      description: category.description,
      isSystem: category.isSystem,
    );
  }

  String _currentTimestamp() {
    return '${DateTime.now().toUtc().toIso8601String().split('.').first}Z';
  }
}
