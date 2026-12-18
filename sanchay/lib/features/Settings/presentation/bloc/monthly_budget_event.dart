import '../../domain/entities/monthly_budget_entity.dart';

abstract class MonthlyBudgetEvent {}

class LoadMonthlyBudget extends MonthlyBudgetEvent {
  final String userId;
  final DateTime month;

  LoadMonthlyBudget(this.userId, this.month);
}

class SaveMonthlyBudget extends MonthlyBudgetEvent {
  final MonthlyBudgetEntity budget;

  SaveMonthlyBudget(this.budget);
}

class DeleteMonthlyBudget extends MonthlyBudgetEvent {
  final String userId;
  final DateTime month;

  DeleteMonthlyBudget(this.userId, this.month);
}