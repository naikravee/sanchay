
import '../entities/expense_entity.dart';
import '../expense_repo.dart';

class UpdateExpenseUseCase {
  final ExpenseRepository repository;

  UpdateExpenseUseCase(this.repository);

  Future<void> call(ExpenseEntity expense) async {
    if (expense.expenseId.trim().isEmpty) {
      throw ArgumentError('Expense ID cannot be empty.');
    }

    if (expense.amount <= 0) {
      throw ArgumentError('Expense amount must be greater than zero.');
    }

    await repository.updateExpense(expense);
  }
}
