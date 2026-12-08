
import '../../domain/entities/expense_entity.dart';

sealed class ExpenseState {
  const ExpenseState();
}

class ExpenseInitial extends ExpenseState {
  const ExpenseInitial();
}

class ExpenseLoading extends ExpenseState {
  const ExpenseLoading();
}

class ExpenseLoaded extends ExpenseState {
  final List<ExpenseEntity> expenses;

  const ExpenseLoaded(this.expenses);
}

class ExpenseError extends ExpenseState {
  final String message;

  const ExpenseError(this.message);
}
