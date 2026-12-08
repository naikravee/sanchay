
import '../entities/expense_entity.dart';
import '../expense_repo.dart';

class GetExpensesUseCase {
  final ExpenseRepository repository;

  GetExpensesUseCase(this.repository);

  Future<List<ExpenseEntity>> call() {
    return repository.getExpenses();
  }

  Future<List<ExpenseEntity>> forDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    if (endDate.isBefore(startDate)) {
      throw ArgumentError('End date cannot be before start date.');
    }

    return repository.getExpensesForDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
