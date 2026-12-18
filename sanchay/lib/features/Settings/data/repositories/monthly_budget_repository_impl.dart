
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/monthly_budget_entity.dart';
import '../../domain/repositories/monthly_budget_repository.dart';

class MonthlyBudgetRepositoryImpl implements MonthlyBudgetRepository {
  final AppDatabase _database;

  MonthlyBudgetRepositoryImpl(this._database);

  @override
  Future<MonthlyBudgetEntity?> getBudgetForMonth(
    String userId,
    DateTime month,
  ) async {
    final monthKey = _formatMonth(month);

    final record = await (_database.select(_database.monthlyBudgets)
          ..where(
            (table) =>
                table.userId.equals(userId) &
                table.budgetMonth.equals(monthKey),
          ))
        .getSingleOrNull();

    if (record == null) return null;

    return _toEntity(record);
  }

  @override
  Future<void> saveMonthlyBudget(MonthlyBudgetEntity budget) async {
    final monthKey = _formatMonth(budget.budgetMonth);

    final existing = await (_database.select(_database.monthlyBudgets)
          ..where(
            (table) =>
                table.userId.equals(budget.userId) &
                table.budgetMonth.equals(monthKey),
          ))
        .getSingleOrNull();

    final now = DateTime.now().toUtc().toIso8601String();

    if (existing != null) {
      await (_database.update(_database.monthlyBudgets)
            ..where((table) => table.budgetId.equals(existing.budgetId)))
          .write(
        MonthlyBudgetsCompanion(
          amount: Value(budget.amount),
          updatedAt: Value(now),
        ),
      );

      return;
    }

    await _database.into(_database.monthlyBudgets).insert(
          MonthlyBudgetsCompanion.insert(
            budgetId: budget.budgetId,
            userId: budget.userId,
            budgetMonth: monthKey,
            amount: budget.amount,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> deleteMonthlyBudget(
    String userId,
    DateTime month,
  ) async {
    final monthKey = _formatMonth(month);

    await (_database.delete(_database.monthlyBudgets)
          ..where(
            (table) =>
                table.userId.equals(userId) &
                table.budgetMonth.equals(monthKey),
          ))
        .go();
  }

  MonthlyBudgetEntity _toEntity(MonthlyBudget record) {
    return MonthlyBudgetEntity(
      budgetId: record.budgetId,
      userId: record.userId,
      budgetMonth: DateTime.parse('${record.budgetMonth}-01'),
      amount: record.amount,
      createdAt: DateTime.parse(record.createdAt),
      updatedAt: DateTime.parse(record.updatedAt),
    );
  }

  String _formatMonth(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }
}