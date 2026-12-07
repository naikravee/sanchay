
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/expense_repo.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final AppDatabase database;

  ExpenseRepositoryImpl(this.database);

  @override
  Future<void> addExpense(ExpenseEntity expense) async {
    final timestamp = _currentTimestamp();

    await database.into(database.expenses).insert(
      ExpensesCompanion.insert(
        expenseId: expense.expenseId,
        userId: expense.userId,
        categoryId: expense.categoryId,
        expenseDate: _formatDate(expense.expenseDate),
        amount: expense.amount,
        paymentMethod: Value(expense.paymentMethod),
        description: Value(expense.description),
        note: Value(expense.note),
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  }

  @override
  Future<List<ExpenseEntity>> getExpenses() async {
    final rows = await (database.select(database.expenses)
          ..where((table) => table.deletedAt.isNull())
          ..orderBy([
            (table) => OrderingTerm.desc(table.expenseDate),
          ]))
        .get();

    return rows.map(_toEntity).toList();
  }

  @override
Future<List<ExpenseEntity>> getExpensesForDateRange({
  required String userId,
  required DateTime startDate,
  required DateTime endDate,
}) async {
  final start = _formatDate(startDate);
  final end = _formatDate(endDate);

  final records = await (database.select(database.expenses)
        ..where(
          (table) =>
              table.userId.equals(userId) &
              table.deletedAt.isNull() &
              table.expenseDate.isBiggerOrEqualValue(start) &
              table.expenseDate.isSmallerOrEqualValue(end),
        )
        ..orderBy([
          (table) => OrderingTerm.desc(table.expenseDate),
        ]))
      .get();

  return records.map(_toEntity).toList();
}

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {
    final existing = await _getExpense(expense.expenseId);

    if (existing == null) {
      throw StateError('Expense not found.');
    }

    await (database.update(database.expenses)
          ..where((table) =>
              table.expenseId.equals(expense.expenseId) &
              table.deletedAt.isNull()))
        .write(
      ExpensesCompanion(
        categoryId: Value(expense.categoryId),
        expenseDate: Value(_formatDate(expense.expenseDate)),
        amount: Value(expense.amount),
        paymentMethod: Value(expense.paymentMethod),
        description: Value(expense.description),
        note: Value(expense.note),
        updatedAt: Value(_currentTimestamp()),
      ),
    );
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    final existing = await _getExpense(expenseId);

    if (existing == null) {
      throw StateError('Expense not found.');
    }

    final timestamp = _currentTimestamp();

    await (database.update(database.expenses)
          ..where((table) =>
              table.expenseId.equals(expenseId) &
              table.deletedAt.isNull()))
        .write(
      ExpensesCompanion(
        deletedAt: Value(timestamp),
        updatedAt: Value(timestamp),
      ),
    );
  }

  Future<Expense?> _getExpense(String expenseId) {
    return (database.select(database.expenses)
          ..where((table) =>
              table.expenseId.equals(expenseId) &
              table.deletedAt.isNull()))
        .getSingleOrNull();
  }

  ExpenseEntity _toEntity(Expense expense) {
    return ExpenseEntity(
      expenseId: expense.expenseId,
      userId: expense.userId,
      categoryId: expense.categoryId,
      expenseDate: DateTime.parse(expense.expenseDate),
      amount: expense.amount,
      paymentMethod: expense.paymentMethod,
      description: expense.description,
      note: expense.note,
    );
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _currentTimestamp() {
    return '${DateTime.now().toUtc().toIso8601String().split('.').first}Z';
  }
}
