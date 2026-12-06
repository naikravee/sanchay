
import 'package:drift/drift.dart';

import 'users.dart';
import 'categories.dart';

class Expenses extends Table {
  TextColumn get expenseId => text()();

  TextColumn get userId => text().references(Users, #userId)();

  TextColumn get categoryId =>
      text().references(Categories, #categoryId)();

  TextColumn get expenseDate => text()();

  IntColumn get amount => integer()();

  TextColumn get paymentMethod => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get note => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {expenseId};

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    "CHECK (length(expense_date) = 10 AND substr(expense_date, 5, 1) = '-' AND substr(expense_date, 8, 1) = '-')",
  ];
}
