import 'package:flutter_test/flutter_test.dart';
import 'package:sanchay/features/Dashboard/domain/usecases/dashboard_summary_usecase.dart';
import 'package:sanchay/features/Expenses/domain/entities/expense_entity.dart';
import 'package:sanchay/features/Expenses/domain/expense_repo.dart';

class FakeExpenseRepository implements ExpenseRepository {
  final List<ExpenseEntity> expenses;

  FakeExpenseRepository(this.expenses);

  @override
  Future<List<ExpenseEntity>> getExpensesForDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return expenses
        .where(
          (expense) =>
              expense.userId == userId &&
              !expense.expenseDate.isBefore(startDate) &&
              !expense.expenseDate.isAfter(endDate),
        )
        .toList();
  }

  @override
  Future<void> addExpense(ExpenseEntity expense) async {}

  @override
  Future<void> deleteExpense(String expenseId) async {}

  @override
  Future<List<ExpenseEntity>> getExpenses() async => expenses;

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {}
}

void main() {
  group('GetDashboardSummaryUseCase', () {
    final expenses = [
      ExpenseEntity(
        expenseId: 'exp_1',
        userId: 'usr_test',
        categoryId: 'cat_food',
        expenseDate: DateTime(2026, 12, 1),
        amount: 10000,
      ),
      ExpenseEntity(
        expenseId: 'exp_2',
        userId: 'usr_test',
        categoryId: 'cat_food',
        expenseDate: DateTime(2026, 12, 2),
        amount: 5000,
      ),
      ExpenseEntity(
        expenseId: 'exp_3',
        userId: 'usr_test',
        categoryId: 'cat_travel',
        expenseDate: DateTime(2026, 12, 3),
        amount: 15000,
      ),
    ];

    test('calculates total, count, daily average and category totals',
        () async {
      final repository = FakeExpenseRepository(expenses);
      final useCase = GetDashboardSummaryUseCase(repository);

      final result = await useCase(
        userId: 'usr_test',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 10),
      );

      expect(result.totalSpent, 30000);
      expect(result.transactionCount, 3);
      expect(result.dailyAverage, 3000);
      expect(result.categoryTotals['cat_food'], 15000);
      expect(result.categoryTotals['cat_travel'], 15000);
    });

    test('returns zero values when no expenses exist', () async {
      final repository = FakeExpenseRepository([]);
      final useCase = GetDashboardSummaryUseCase(repository);

      final result = await useCase(
        userId: 'usr_test',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );

      expect(result.totalSpent, 0);
      expect(result.transactionCount, 0);
      expect(result.dailyAverage, 0);
      expect(result.categoryTotals, isEmpty);
    });

    test('calculates daily average for a single day', () async {
      final repository = FakeExpenseRepository(expenses);
      final useCase = GetDashboardSummaryUseCase(repository);

      final result = await useCase(
        userId: 'usr_test',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 1),
      );

      expect(result.totalSpent, 10000);
      expect(result.dailyAverage, 10000);
    });
  });
}