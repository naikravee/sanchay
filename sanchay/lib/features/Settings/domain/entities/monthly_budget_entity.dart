class MonthlyBudgetEntity {
  final String budgetId;
  final String userId;
  final DateTime budgetMonth;
  final int amount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MonthlyBudgetEntity({
    required this.budgetId,
    required this.userId,
    required this.budgetMonth,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });
}