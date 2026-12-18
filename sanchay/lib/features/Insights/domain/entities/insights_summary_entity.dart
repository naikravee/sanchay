class InsightsSummaryEntity {
  final int totalSpent;
  final int transactionCount;
  final int dailyAverage;
  final Map<String, int> categoryTotals;
  final Map<int, int> dailyTotals;
  final int previousMonthTotal;

  const InsightsSummaryEntity({
    required this.totalSpent,
    required this.transactionCount,
    required this.dailyAverage,
    required this.categoryTotals,
    required this.dailyTotals,
    required this.previousMonthTotal,
  });
}