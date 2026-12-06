import 'package:drift/drift.dart';

import 'users.dart';

class Categories extends Table {
  TextColumn get categoryId => text()();

  TextColumn get name => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  TextColumn get createdBy => text().nullable().references(Users, #userId)();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {categoryId};

  @override
  List<String> get customConstraints => ['CHECK (is_system IN (0, 1))'];
}
