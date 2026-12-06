
import 'package:drift/drift.dart';

import 'users.dart';

class MonthlyIncomes extends Table {
  TextColumn get incomeId => text()();

  TextColumn get userId => text().references(Users, #userId)();

  TextColumn get incomeMonth => text()();

  IntColumn get amount => integer()();

  TextColumn get source => text().nullable()();

  TextColumn get note => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {incomeId};

  @override
  List<String> get customConstraints => [
    'UNIQUE (user_id, income_month)',
    'CHECK (amount > 0)',
    "CHECK (length(income_month) = 7 AND substr(income_month, 5, 1) = '-' AND CAST(substr(income_month, 6, 2) AS INTEGER) BETWEEN 1 AND 12)",
  ];
}
