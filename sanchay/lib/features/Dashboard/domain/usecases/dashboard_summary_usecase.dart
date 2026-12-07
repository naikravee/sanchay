import '../../../Expenses/domain/expense_repo.dart';
import '../entities/dashboard_summary_entity.dart';

class GetDashboardSummaryUseCase {
  final ExpenseRepository _expenseRepository;

  GetDashboardSummaryUseCase(this._expenseRepository);

  Future<DashboardSummaryEntity> call({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final expenses = await _expenseRepository.getExpensesForDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    var totalSpent = 0;
    final categoryTotals = <String, int>{};

    for (final expense in expenses) {
      totalSpent += expense.amount;

      categoryTotals.update(
        expense.categoryId,
        (amount) => amount + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    final days = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    ).difference(
      DateTime(startDate.year, startDate.month, startDate.day),
    ).inDays + 1;

    return DashboardSummaryEntity(
      totalSpent: totalSpent,
      transactionCount: expenses.length,
      dailyAverage: days > 0 ? totalSpent ~/ days : 0,
      categoryTotals: categoryTotals,
    );
  }
}