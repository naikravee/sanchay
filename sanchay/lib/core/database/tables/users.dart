
import 'package:drift/drift.dart';

class Users extends Table {
  TextColumn get userId => text()();

  TextColumn get username => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {userId};
}
