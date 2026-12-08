
import '../entities/monthly_income_entity.dart';
import '../repositories/monthly_income_repository.dart';

class GetMonthlyIncomeUseCase {
  final MonthlyIncomeRepository repository;

  GetMonthlyIncomeUseCase(this.repository);

  Future<MonthlyIncomeEntity?> call({
    required String userId,
    required DateTime month,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    return repository.getIncomeForMonth(userId, month);
  }
}
