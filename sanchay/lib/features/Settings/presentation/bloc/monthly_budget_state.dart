import '../../domain/entities/monthly_budget_entity.dart';

abstract class MonthlyBudgetState {}

class MonthlyBudgetInitial extends MonthlyBudgetState {}

class MonthlyBudgetLoading extends MonthlyBudgetState {}

class MonthlyBudgetLoaded extends MonthlyBudgetState {
  final MonthlyBudgetEntity? budget;

  MonthlyBudgetLoaded(this.budget);
}

class MonthlyBudgetError extends MonthlyBudgetState {
  final String message;

  MonthlyBudgetError(this.message);
}