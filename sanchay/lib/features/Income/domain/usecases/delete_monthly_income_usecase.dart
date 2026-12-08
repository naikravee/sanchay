
import '../repositories/monthly_income_repository.dart';

class DeleteMonthlyIncomeUseCase {
  final MonthlyIncomeRepository repository;

  DeleteMonthlyIncomeUseCase(this.repository);

  Future<void> call({
    required String userId,
    required DateTime month,
  }) async {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User ID cannot be empty.');
    }

    await repository.deleteMonthlyIncome(userId, month);
  }
}
