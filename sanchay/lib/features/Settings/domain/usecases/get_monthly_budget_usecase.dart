import '../entities/monthly_budget_entity.dart';
import '../repositories/monthly_budget_repository.dart';

class GetMonthlyBudgetUseCase {
  final MonthlyBudgetRepository _repository;

  GetMonthlyBudgetUseCase(this._repository);

  Future<MonthlyBudgetEntity?> call(String userId, DateTime month) {
    return _repository.getBudgetForMonth(userId, month);
  }
}