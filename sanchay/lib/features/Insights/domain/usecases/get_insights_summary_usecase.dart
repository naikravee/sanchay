import '../../../Expenses/domain/expense_repo.dart';
import '../entities/insights_summary_entity.dart';

class GetInsightsSummaryUseCase {
  final ExpenseRepository _expenseRepository;

  GetInsightsSummaryUseCase(this._expenseRepository);

  Future<InsightsSummaryEntity> call({
    required String userId,
    required DateTime month,
  }) async {
    final selectedMonth = DateTime(month.year, month.month);
    final startDate = selectedMonth;
    final endDate = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    );

    final previousMonth = DateTime(
      selectedMonth.year,
      selectedMonth.month - 1,
    );

    final previousStart = previousMonth;
    final previousEnd = DateTime(
      previousMonth.year,
      previousMonth.month + 1,
      0,
    );

    final expenses = await _expenseRepository.getExpensesForDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    final previousExpenses =
        await _expenseRepository.getExpensesForDateRange(
      userId: userId,
      startDate: previousStart,
      endDate: previousEnd,
    );

    var totalSpent = 0;
    var previousMonthTotal = 0;

    final categoryTotals = <String, int>{};
    final dailyTotals = <int, int>{};

    for (final expense in expenses) {
      totalSpent += expense.amount;

      categoryTotals.update(
        expense.categoryId,
        (amount) => amount + expense.amount,
        ifAbsent: () => expense.amount,
      );

      final day = expense.expenseDate.day;

      dailyTotals.update(
        day,
        (amount) => amount + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    for (final expense in previousExpenses) {
      previousMonthTotal += expense.amount;
    }

    final daysInMonth = endDate.day;

    return InsightsSummaryEntity(
      totalSpent: totalSpent,
      transactionCount: expenses.length,
      dailyAverage:
          daysInMonth > 0 ? totalSpent ~/ daysInMonth : 0,
      categoryTotals: categoryTotals,
      dailyTotals: dailyTotals,
      previousMonthTotal: previousMonthTotal,
    );
  }
}