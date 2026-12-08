
import '../expense_repo.dart';

class DeleteExpenseUseCase {
  final ExpenseRepository repository;

  DeleteExpenseUseCase(this.repository);

  Future<void> call(String expenseId) async {
    if (expenseId.trim().isEmpty) {
      throw ArgumentError('Expense ID cannot be empty.');
    }

    await repository.deleteExpense(expenseId);
  }
}
