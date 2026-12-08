
import '../entities/expense_entity.dart';
import '../expense_repo.dart';

class AddExpenseUseCase {
  final ExpenseRepository repository;

  AddExpenseUseCase(this.repository);

  Future<void> call(ExpenseEntity expense) async {
    if (expense.expenseId.trim().isEmpty) {
      throw ArgumentError('Expense ID cannot be empty.');
    }

    if (expense.userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    if (expense.categoryId.trim().isEmpty) {
      throw ArgumentError('Category ID cannot be empty.');
    }

    if (expense.amount <= 0) {
      throw ArgumentError('Expense amount must be greater than zero.');
    }

    await repository.addExpense(expense);
  }
}
