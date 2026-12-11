
import '../../domain/entities/monthly_income_entity.dart';

sealed class MonthlyIncomeState {
  const MonthlyIncomeState();
}

class MonthlyIncomeInitial extends MonthlyIncomeState {
  const MonthlyIncomeInitial();
}

class MonthlyIncomeLoading extends MonthlyIncomeState {
  const MonthlyIncomeLoading();
}

class MonthlyIncomeLoaded extends MonthlyIncomeState {
  final MonthlyIncomeEntity? income;

  const MonthlyIncomeLoaded(this.income);
}

class MonthlyIncomeError extends MonthlyIncomeState {
  final String message;

  const MonthlyIncomeError(this.message);
}
