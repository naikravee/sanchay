
import '../entities/monthly_income_entity.dart';
import '../repositories/monthly_income_repository.dart';

class SaveMonthlyIncomeUseCase {
  final MonthlyIncomeRepository repository;

  SaveMonthlyIncomeUseCase(this.repository);

  Future<void> call(MonthlyIncomeEntity income) async {
    if (income.userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    if (income.amount <= 0) {
      throw ArgumentError('Monthly income must be greater than zero.');
    }

    await repository.saveMonthlyIncome(income);
  }
}
