
import '../../domain/entities/monthly_income_entity.dart';

sealed class MonthlyIncomeEvent {
  const MonthlyIncomeEvent();
}

class LoadMonthlyIncome extends MonthlyIncomeEvent {
  final String userId;
  final DateTime month;

  const LoadMonthlyIncome({
    required this.userId,
    required this.month,
  });
}

class SaveMonthlyIncome extends MonthlyIncomeEvent {
  final MonthlyIncomeEntity income;

  const SaveMonthlyIncome(this.income);
}

class DeleteMonthlyIncome extends MonthlyIncomeEvent {
  final String userId;
  final DateTime month;

  const DeleteMonthlyIncome({
    required this.userId,
    required this.month,
  });
}
