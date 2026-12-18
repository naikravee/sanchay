import '../repositories/monthly_budget_repository.dart';

class DeleteMonthlyBudgetUseCase {
  final MonthlyBudgetRepository _repository;

  DeleteMonthlyBudgetUseCase(this._repository);

  Future<void> call(String userId, DateTime month) {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    return _repository.deleteMonthlyBudget(userId, month);
  }
}