import '../entities/monthly_budget_entity.dart';
import '../repositories/monthly_budget_repository.dart';

class SaveMonthlyBudgetUseCase {
  final MonthlyBudgetRepository _repository;

  SaveMonthlyBudgetUseCase(this._repository);

  Future<void> call(MonthlyBudgetEntity budget) {
    if (budget.userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    if (budget.amount <= 0) {
      throw ArgumentError('Budget amount must be greater than zero');
    }

    return _repository.saveMonthlyBudget(budget);
  }
}