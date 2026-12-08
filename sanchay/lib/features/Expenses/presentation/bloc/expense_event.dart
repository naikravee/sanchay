
import '../../domain/entities/expense_entity.dart';

sealed class ExpenseEvent {
  const ExpenseEvent();
}

class LoadExpenses extends ExpenseEvent {
  const LoadExpenses();
}

class AddExpense extends ExpenseEvent {
  final ExpenseEntity expense;

  const AddExpense(this.expense);
}

class UpdateExpense extends ExpenseEvent {
  final ExpenseEntity expense;

  const UpdateExpense(this.expense);
}

class DeleteExpense extends ExpenseEvent {
  final String expenseId;

  const DeleteExpense(this.expenseId);
}
