import '../entities/monthly_income_entity.dart';

abstract interface class MonthlyIncomeRepository {
  Future<MonthlyIncomeEntity?> getIncomeForMonth(
    String userId,
    DateTime month,
  );

  Future<void> saveMonthlyIncome(MonthlyIncomeEntity income);

  Future<void> deleteMonthlyIncome(
    String userId,
    DateTime month,
  );
}