import 'package:drift/drift.dart';

import 'users.dart';

class MonthlyBudgets extends Table {
  TextColumn get budgetId => text()();

  TextColumn get userId => text().references(Users, #userId)();

  TextColumn get budgetMonth => text()();

  IntColumn get amount => integer()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {budgetId};

  @override
  List<String> get customConstraints => [
    'UNIQUE (user_id, budget_month)',
    'CHECK (amount > 0)',
    "CHECK (length(budget_month) = 7 AND substr(budget_month, 5, 1) = '-' AND CAST(substr(budget_month, 6, 2) AS INTEGER) BETWEEN 1 AND 12)",
  ];
}