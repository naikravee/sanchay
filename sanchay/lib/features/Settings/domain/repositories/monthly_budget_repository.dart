import '../entities/monthly_budget_entity.dart';

abstract interface class MonthlyBudgetRepository {
  Future<MonthlyBudgetEntity?> getBudgetForMonth(
    String userId,
    DateTime month,
  );

  Future<void> saveMonthlyBudget(MonthlyBudgetEntity budget);

  Future<void> deleteMonthlyBudget(String userId, DateTime month);
}